#!/bin/bash

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2021-present Shanti Gilbert (https://github.com/shantigilbert)
# Copyright (C) 2023 JELOS (https://github.com/JustEnoughLinuxOS)

# Source predefined functions and variables
. /etc/profile
set_kill set "-9 yabasanshiro"

ROM_DIR="/storage/roms/saturn/yabasanshiro"
CONFIG_DIR="/storage/.config/yabasanshiro"
SOURCE_DIR="/usr/config/yabasanshiro"
BIOS_BACKUP="/storage/roms/bios/yabasanshiro"
SAVESTATE_DIR="/storage/roms/savestates/saturn/yabasanshiro/"

if [ ! -d "${ROM_DIR}" ]
then
  mkdir -p "${ROM_DIR}"
fi

if [ ! -d "${BIOS_BACKUP}" ]
then
  mkdir -p "${BIOS_BACKUP}"
fi

if [ ! -d "${CONFIG_DIR}" ]
then
  mkdir -p "${CONFIG_DIR}"
fi

if [ ! -d "${SAVESTATE_DIR}" ]
then
  mkdir -p "${SAVESTATE_DIR}"
fi

# GKD: per-game button mapping. YabaSanshiro only reads keymapv2.json, shared by every game.
# When keymaps/<game file>.json exists (written by the GKD manager) it is put in place for this
# game and the shared file is put back when the game ends; key changes made in the game's own
# menu stay with that game. A run that never ended (power loss) is undone first. The GKD manager
# looks for "keymapv2.active" in this script to know per-game files are supported.
KEYMAP="${CONFIG_DIR}/keymapv2.json"
KEYMAP_SHARED="${CONFIG_DIR}/keymapv2.shared.json"
KEYMAP_ACTIVE="${CONFIG_DIR}/keymapv2.active"
gkd_keymap_restore() {
  [ -e "${KEYMAP_ACTIVE}" ] || return 0
  local own
  own="$(cat "${KEYMAP_ACTIVE}")"
  # copy the game's mapping back unless the swap never happened (file still the shared one)
  if [ -n "${own}" ] && [ -e "${KEYMAP}" ] && ! cmp -s "${KEYMAP}" "${KEYMAP_SHARED}"; then
    cp -f "${KEYMAP}" "${own}"
  fi
  if [ -e "${KEYMAP_SHARED}" ]; then
    mv -f "${KEYMAP_SHARED}" "${KEYMAP}"
  else
    rm -f "${KEYMAP}"
  fi
  rm -f "${KEYMAP_ACTIVE}"
  sync
}
gkd_keymap_restore

if [ ! -e "${CONFIG_DIR}/input.cfg" ]
then
  rm -f ${CONFIG_DIR}/keymapv2.json

  # Handle inputplumber platforms first
  if [[ "${HW_DEVICE}" =~ RK3576|SM6115|SM4450|SM8550|SM8650|SM8750|SM8250 ]]; then
    GAMEPAD="'Sony Interactive Entertainment DualSense Wireless Controller'"
  else
    # Check for js0, else fall back to joypad
    if grep -q "js0" /proc/bus/input/devices; then
      GAMEPAD="'$(grep -b4 js0 /proc/bus/input/devices | awk 'BEGIN {FS="\""}; /Name/ {printf $2}')'"
    else
      GAMEPAD="'$(grep -b4 joypad /proc/bus/input/devices | awk 'BEGIN {FS="\""}; /Name/ {printf $2}')'"
    fi
  fi

  GAMEPADCONFIG=$(xmlstarlet sel -t -c "//inputList/inputConfig[@deviceName=${GAMEPAD}]" -n /storage/.emulationstation/es_input.cfg)

  MAPPING_FILE="/usr/config/yabasanshiro/devices/keymapv2_$(eval echo $GAMEPAD).json"
  if [ -e "${MAPPING_FILE}" ]; then
    cp ${MAPPING_FILE} ${CONFIG_DIR}/keymapv2.json
  fi

  if [ ! -z "${GAMEPADCONFIG}" ]
  then
    cat <<EOF >${CONFIG_DIR}/input.cfg
<?xml version="1.0"?>
<inputList>
${GAMEPADCONFIG}
</inputList>
EOF
  fi
fi

BIOS=""
GAME=$(echo "${1}"| sed "s#^/.*/##")
PLATFORM=$(echo "${2}"| sed "s#^/.*/##")
USE_BIOS=$(get_setting use_hlebios "${PLATFORM}" "${GAME}")
if [ ! "${USE_BIOS}" = 1 ]
then
  USE_BIOS=$(get_setting use_hlebios "${PLATFORM}")
fi

if [ "$USE_BIOS" = 1 ]
then
  for BIOS in saturn_bios.bin sega_101.bin mpr-17933.bin mpr-18811-mx.ic1 mpr-19367-mx.ic1 stvbios.zip
  do
    BIOS=$(find /storage/roms/bios -name ${BIOS} -print 2>/dev/null)
    if [ ! -z "${BIOS}" ]
    then
      BIOS="-b ${BIOS}"
      break
    fi
  done
fi

if [ ! -e "${CONFIG_DIR}/${GAME}.config" ]
then
  cp -f ${SOURCE_DIR}/.config "${CONFIG_DIR}/${GAME}.config"
fi

#Set the cores to use
CORES=$(get_setting "cores" "${PLATFORM}" "${GAME}")
if [ "${CORES}" = "little" ]
then
  EMUPERF="${SLOW_CORES}"
elif [ "${CORES}" = "big" ]
then
  EMUPERF="${FAST_CORES}"
else
  ### All..
  unset EMUPERF
fi

# GKD: this game's own button mapping (see gkd_keymap_restore above)
GAME_KEYMAP="${CONFIG_DIR}/keymaps/${GAME}.json"
if [ -s "${GAME_KEYMAP}" ]; then
  rm -f "${KEYMAP_SHARED}"
  [ -e "${KEYMAP}" ] && cp -f "${KEYMAP}" "${KEYMAP_SHARED}"
  cp -f "${GAME_KEYMAP}" "${KEYMAP}.gkdtmp"
  echo "${GAME_KEYMAP}" >"${KEYMAP_ACTIVE}"
  mv -f "${KEYMAP}.gkdtmp" "${KEYMAP}"
  sync
fi

echo "Command: yabasanshiro -r 2 -i "${1}" ${BIOS}" >>/var/log/exec.log 2>&1
${EMUPERF} yabasanshiro -r 2 -i "${1}" ${BIOS} >>/var/log/exec.log 2>&1 ||:
gkd_keymap_restore
