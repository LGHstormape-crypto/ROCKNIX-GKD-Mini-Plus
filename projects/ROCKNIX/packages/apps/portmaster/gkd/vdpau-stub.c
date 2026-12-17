/* SPDX-License-Identifier: MIT
 * GameKiddy GKD Mini Plus: stand-in for libvdpau.so.1. The FFmpeg 4 libraries in /usr/lib/compat
 * (PortMaster ports, e.g. Aleph One / Marathon) are linked against it, and ROCKNIX does not ship
 * libvdpau, so such ports did not start at all. There is no VDPAU here: its only entry point
 * always answers "no implementation", exactly what the real library does without a driver. */
#include <stdint.h>
#include <stddef.h>

#define VDP_STATUS_NO_IMPLEMENTATION 1

int vdp_device_create_x11(void *display, int screen, uint32_t *device, void **get_proc_address)
{
	(void)display;
	(void)screen;
	if (device != NULL)
		*device = 0;
	if (get_proc_address != NULL)
		*get_proc_address = NULL;
	return VDP_STATUS_NO_IMPLEMENTATION;
}
