/* SPDX-License-Identifier: GPL-2.0 */
/*
 * gkd-colord - system-wide screen colour via wlr-gamma-control-unstable-v1.
 * Settings file /run/gkd-color: "R G B GAMMA". SIGHUP re-reads it.
 */
#define _GNU_SOURCE
#include <errno.h>
#include <math.h>
#include <poll.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/mman.h>
#include <sys/signalfd.h>
#include <unistd.h>
#include <wayland-client.h>
#include "wlr-gamma-control-unstable-v1-client-protocol.h"

#define SETTINGS_FILE "/run/gkd-color"

struct settings { double r, g, b, gamma; };

struct output {
	struct output *next;
	struct wl_output *wl;
	uint32_t name;
	struct zwlr_gamma_control_v1 *ctl;
	uint32_t size;
};

static struct wl_display *display;
static struct wl_registry *registry;
static struct zwlr_gamma_control_manager_v1 *manager;
static struct output *outputs;
static struct settings cur = { 1, 1, 1, 1 };

static int is_identity(const struct settings *s)
{
	return s->r == 1.0 && s->g == 1.0 && s->b == 1.0 && s->gamma == 1.0;
}

static void load_settings(void)
{
	struct settings s = { 1, 1, 1, 1 };
	FILE *f = fopen(SETTINGS_FILE, "r");
	if (f) {
		double v[4];
		if (fscanf(f, "%lf %lf %lf %lf", &v[0], &v[1], &v[2], &v[3]) == 4 &&
		    isfinite(v[0]) && isfinite(v[1]) && isfinite(v[2]) &&
		    isfinite(v[3]) && v[3] > 0) {
			s.r = v[0] < 0 ? 0 : v[0] > 1 ? 1 : v[0];
			s.g = v[1] < 0 ? 0 : v[1] > 1 ? 1 : v[1];
			s.b = v[2] < 0 ? 0 : v[2] > 1 ? 1 : v[2];
			s.gamma = v[3];
		}
		fclose(f);
	}
	cur = s;
}

static void fill_ramp(uint16_t *dst, uint32_t n, double gain, double gamma)
{
	for (uint32_t i = 0; i < n; i++) {
		double x = n > 1 ? (double)i / (double)(n - 1) : 0.0;
		double v = gain * pow(x, 1.0 / gamma) * 65535.0 + 0.5;
		dst[i] = v < 0 ? 0 : v > 65535 ? 65535 : (uint16_t)v;
	}
}

static void send_gamma(struct output *o)
{
	size_t bytes = (size_t)o->size * 3 * sizeof(uint16_t);
	int fd = memfd_create("gkd-gamma", MFD_CLOEXEC);
	if (fd < 0) {
		perror("gkd-colord: memfd_create");
		return;
	}
	if (ftruncate(fd, (off_t)bytes) < 0) {
		perror("gkd-colord: ftruncate");
		close(fd);
		return;
	}
	uint16_t *m = mmap(NULL, bytes, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
	if (m == MAP_FAILED) {
		perror("gkd-colord: mmap");
		close(fd);
		return;
	}
	fill_ramp(m, o->size, cur.r, cur.gamma);
	fill_ramp(m + o->size, o->size, cur.g, cur.gamma);
	fill_ramp(m + 2 * (size_t)o->size, o->size, cur.b, cur.gamma);
	munmap(m, bytes);
	zwlr_gamma_control_v1_set_gamma(o->ctl, fd);
	close(fd);
}

static void gamma_size(void *data, struct zwlr_gamma_control_v1 *c, uint32_t size)
{
	struct output *o = data;
	(void)c;
	o->size = size;
	if (size > 0 && !is_identity(&cur))
		send_gamma(o);
}

static void gamma_failed(void *data, struct zwlr_gamma_control_v1 *c)
{
	struct output *o = data;
	fprintf(stderr, "gkd-colord: gamma control failed for output %u\n", o->name);
	zwlr_gamma_control_v1_destroy(c);
	o->ctl = NULL;
	o->size = 0;
}

static const struct zwlr_gamma_control_v1_listener gamma_listener = {
	.gamma_size = gamma_size,
	.failed = gamma_failed,
};

static void destroy_ctl(struct output *o)
{
	if (o->ctl) {
		zwlr_gamma_control_v1_destroy(o->ctl);
		o->ctl = NULL;
		o->size = 0;
	}
}

static void apply_output(struct output *o)
{
	if (!manager)
		return;
	if (is_identity(&cur)) {
		destroy_ctl(o);
		return;
	}
	if (!o->ctl) {
		o->ctl = zwlr_gamma_control_manager_v1_get_gamma_control(manager, o->wl);
		zwlr_gamma_control_v1_add_listener(o->ctl, &gamma_listener, o);
	} else if (o->size > 0) {
		send_gamma(o);
	}
}

/*
 * RK3566 (VOP2, rk356x path) ignores a new gamma table while the LUT is enabled: only the first
 * table after the LUT was off reaches the hardware. So on every change drop the controls (the
 * compositor commits with the LUT off), let a couple of frames pass, then set the new table on
 * fresh controls.
 */
static void apply_all(void)
{
	int had = 0;
	for (struct output *o = outputs; o; o = o->next) {
		if (o->ctl) {
			destroy_ctl(o);
			had = 1;
		}
	}
	if (had && !is_identity(&cur)) {
		wl_display_roundtrip(display);
		struct timespec ts = { 0, 120 * 1000 * 1000 };
		nanosleep(&ts, NULL);
		wl_display_roundtrip(display);
	}
	for (struct output *o = outputs; o; o = o->next)
		apply_output(o);
}

static void registry_global(void *data, struct wl_registry *reg, uint32_t name,
			    const char *iface, uint32_t version)
{
	(void)data;
	if (!strcmp(iface, zwlr_gamma_control_manager_v1_interface.name)) {
		manager = wl_registry_bind(reg, name,
			&zwlr_gamma_control_manager_v1_interface, 1);
		apply_all();
	} else if (!strcmp(iface, wl_output_interface.name)) {
		struct output *o = calloc(1, sizeof(*o));
		if (!o)
			return;
		o->name = name;
		o->wl = wl_registry_bind(reg, name, &wl_output_interface,
					 version < 1 ? version : 1);
		o->next = outputs;
		outputs = o;
		apply_output(o);
	}
}

static void registry_remove(void *data, struct wl_registry *reg, uint32_t name)
{
	(void)data; (void)reg;
	for (struct output **p = &outputs; *p; p = &(*p)->next) {
		if ((*p)->name == name) {
			struct output *o = *p;
			*p = o->next;
			destroy_ctl(o);
			wl_output_destroy(o->wl);
			free(o);
			return;
		}
	}
}

static const struct wl_registry_listener registry_listener = {
	.global = registry_global,
	.global_remove = registry_remove,
};

static void cleanup(void)
{
	while (outputs) {
		struct output *o = outputs;
		outputs = o->next;
		destroy_ctl(o);
		wl_output_destroy(o->wl);
		free(o);
	}
	if (manager) {
		zwlr_gamma_control_manager_v1_destroy(manager);
		manager = NULL;
	}
	if (registry) {
		wl_registry_destroy(registry);
		registry = NULL;
	}
	if (display) {
		wl_display_flush(display);
		wl_display_disconnect(display);
		display = NULL;
	}
}

/* Returns 1 to reconnect, 0 to exit. */
static int run_session(int sfd)
{
	display = wl_display_connect(NULL);
	if (!display)
		return 1;
	registry = wl_display_get_registry(display);
	wl_registry_add_listener(registry, &registry_listener, NULL);
	if (wl_display_roundtrip(display) < 0 || wl_display_roundtrip(display) < 0) {
		cleanup();
		return 1;
	}
	if (!manager)
		fprintf(stderr, "gkd-colord: compositor lacks wlr-gamma-control\n");

	int ret = 1;
	for (;;) {
		while (wl_display_prepare_read(display) != 0)
			if (wl_display_dispatch_pending(display) < 0)
				goto out;
		if (wl_display_flush(display) < 0 && errno != EAGAIN) {
			wl_display_cancel_read(display);
			goto out;
		}
		struct pollfd pfd[2] = {
			{ .fd = wl_display_get_fd(display), .events = POLLIN },
			{ .fd = sfd, .events = POLLIN },
		};
		if (poll(pfd, 2, -1) < 0 && errno != EINTR) {
			wl_display_cancel_read(display);
			goto out;
		}
		if (pfd[0].revents & (POLLIN | POLLERR | POLLHUP)) {
			if (wl_display_read_events(display) < 0)
				goto out;
		} else {
			wl_display_cancel_read(display);
		}
		if (wl_display_dispatch_pending(display) < 0)
			goto out;
		if (pfd[1].revents & POLLIN) {
			struct signalfd_siginfo si;
			while (read(sfd, &si, sizeof(si)) == (ssize_t)sizeof(si)) {
				if (si.ssi_signo == SIGHUP) {
					load_settings();
					apply_all();
				} else {
					ret = 0;
					goto out;
				}
			}
		}
	}
out:
	cleanup();
	return ret;
}

int main(void)
{
	sigset_t mask;
	sigemptyset(&mask);
	sigaddset(&mask, SIGHUP);
	sigaddset(&mask, SIGTERM);
	sigaddset(&mask, SIGINT);
	sigprocmask(SIG_BLOCK, &mask, NULL);
	signal(SIGPIPE, SIG_IGN);
	int sfd = signalfd(-1, &mask, SFD_CLOEXEC | SFD_NONBLOCK);
	if (sfd < 0) {
		perror("gkd-colord: signalfd");
		return 1;
	}
	for (;;) {
		load_settings();
		if (!run_session(sfd))
			break;
		/* Wait 2 s before reconnecting; SIGTERM/SIGINT ends it. */
		struct timespec ts = { 2, 0 };
		sigset_t term;
		sigemptyset(&term);
		sigaddset(&term, SIGTERM);
		sigaddset(&term, SIGINT);
		if (sigtimedwait(&term, NULL, &ts) > 0)
			break;
	}
	return 0;
}
