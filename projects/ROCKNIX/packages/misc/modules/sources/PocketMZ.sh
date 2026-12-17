#!/bin/bash
# SPDX-License-Identifier: MIT
# Tools entry: the PocketMZ game menu (RPG Maker MV/MZ games in roms/rpgmaker).
# /usr/bin/pocketmz installs the runtime into /storage/pocketmz from a pocketmz.tar package on
# first use (it is not part of the image). From PocketMZ modules/, plus the GKD line below.
. /etc/profile
# GKD: ES runs Tools entries inside a foot terminal; park it on a workspace that is never shown so
# it cannot cover the PocketMZ window (same as "Start wiliwili.sh").
swaymsg "[pid=${PPID}] move container to workspace gkd-hidden" >/dev/null 2>&1
if [ -x /usr/bin/pocketmz ]; then exec /usr/bin/pocketmz menu; fi
exec /storage/pocketmz/pocketmz-menu.sh
