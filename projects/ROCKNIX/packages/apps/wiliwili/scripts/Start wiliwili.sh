#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
. /etc/profile

# ES runs Tools entries inside a foot terminal. Park it on a workspace that is never shown, so it
# never shares the screen with wiliwili when wiliwili leaves fullscreen (e.g. after an overlay).
# Not the scratchpad: sway still drew the scratchpad terminal over wiliwili's top-left corner
# (seen with the screen colour LUT on, i.e. composited output).
swaymsg "[pid=${PPID}] move container to workspace gkd-hidden" >/dev/null 2>&1

/usr/bin/start_wiliwili.sh >/var/log/wiliwili.log 2>&1
