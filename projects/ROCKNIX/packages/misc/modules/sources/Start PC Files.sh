#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# GameKiddy GKD Mini Plus: "PC files" in Tools - the PC's OpenList (WebDAV) in the file manager,
# see the device quirk's bin/gkd-pcfiles. Other devices have no such tool.

. /etc/profile

TOOL="/usr/lib/autostart/quirks/devices/GameKiddy GKD Mini Plus/bin/gkd-pcfiles"
[ -x "${TOOL}" ] && exec "${TOOL}"
echo "PC files: not available on this device."
sleep 4
