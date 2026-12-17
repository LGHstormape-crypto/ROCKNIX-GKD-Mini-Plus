#!/bin/bash
set -euo pipefail

if [ -d "$PWD/target/gkd" ] || compgen -G "$PWD/build.*" >/dev/null 2>&1; then
  DIST_DIR="$PWD"
else
  DIST_DIR="$HOME/gkd-rocknix/distribution"
fi
cd "$DIST_DIR"

T=build.ROCKNIX-RK3566.aarch64/toolchain/bin
export PATH="$PATH:$PWD/$T"
export MTOOLS_SKIP_CHECK=1

W="${GKD_TMP_DIR:-/tmp/gkd-verify-$$}"
rm -rf "$W"
mkdir -p "$W"
trap 'rm -rf "$W"' EXIT

IMG=$(ls -t target/gkd/*GKD-Mini-Plus.img.gz | head -1)
gunzip -c "$IMG" > "$W/img"

VENDOR_BOOT_SHA="d513832c452658ff40eaebd33afb279545104397e94f5636cfb47e9c82a303b3"
ACTUAL_BOOT_SHA=$(dd if="$W/img" bs=512 skip=64 count=32704 status=none | sha256sum | awk '{print $1}')
echo "bootloader region: $ACTUAL_BOOT_SHA (vendor $VENDOR_BOOT_SHA)"
[ "$ACTUAL_BOOT_SHA" = "$VENDOR_BOOT_SHA" ] || { echo "ERROR: vendor bootloader sha256 mismatch!" >&2; exit 1; }

F="$W/img@@$((32768*512))"
mdir -i "$F" :: | grep -iE "boot|KERNEL|SYSTEM|extlinux|device"
mdir -i "$F" ::/boot.scr >/dev/null
mdir -i "$F" ::/extlinux
if mdir -i "$F" ::/extlinux/extlinux.conf >/dev/null 2>&1; then
  echo "ERROR: ::/extlinux/extlinux.conf must be disabled (.off or removed)!" >&2
  exit 1
fi
mdir -i "$F" ::/device_trees | grep -i gkd

mcopy -i "$F" ::/SYSTEM "$W/SYSTEM"
unsquashfs -l "$W/SYSTEM" 2>/dev/null > "$W/list"
grep -E "GameKiddy GKD Mini Plus|gkd-mini-plus|gkd-brcmfmac" "$W/list"

unsquashfs -d "$W/x" "$W/SYSTEM" usr/bin/automount usr/bin/gptokeyb usr/config/PortMaster/mapper.txt >/dev/null 2>&1 || true
grep -c DEVICE_GAMES_CARD_ROOT "$W/x/usr/bin/automount"
test -x "$W/x/usr/bin/gptokeyb"
test -x "$W/x/usr/config/PortMaster/mapper.txt"

J=$(grep "rocknix-joypad.ko$" "$W/list" | head -1 | sed "s#^squashfs-root/##")
unsquashfs -d "$W/y" "$W/SYSTEM" "$J" >/dev/null 2>&1
strings "$W/y/$J" | grep -c rumble_enable
