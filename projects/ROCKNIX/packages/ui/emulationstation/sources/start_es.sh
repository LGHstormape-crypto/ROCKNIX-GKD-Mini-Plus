#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2024 ROCKNIX (https://github.com/ROCKNIX)

### setup is the same
. $(dirname $0)/es_settings

### GKD: a device quirk may ship a splash picture (bin/gkd-splash.png). Shown while ES loads
### instead of a black screen; es-theme-art-book-next centres it and moves the progress bar down.
SPLASH="/usr/lib/autostart/quirks/devices/${QUIRK_DEVICE}/bin/gkd-splash.png"
if [ -f "${SPLASH}" ]; then
  emulationstation --log-path /var/log --splash-image "${SPLASH}"
else
  emulationstation --log-path /var/log --no-splash
fi
