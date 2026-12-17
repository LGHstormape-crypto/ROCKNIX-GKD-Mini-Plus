#!/bin/bash
# Extract the boot-partition files of a GKD image for an in-place update (keeps /storage).
set -euo pipefail

if [ -d "$PWD/target/gkd" ] || compgen -G "$PWD/build.*" >/dev/null 2>&1; then
  DIST_DIR="$PWD"
else
  DIST_DIR="$HOME/gkd-rocknix/distribution"
fi
cd "$DIST_DIR"

export PATH="$PATH:$PWD/build.ROCKNIX-RK3566.aarch64/toolchain/bin"
export MTOOLS_SKIP_CHECK=1

TMP="${GKD_TMP_DIR:-/tmp/gkd-extract-$$}"
rm -rf "$TMP"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

IMG=$(ls -t target/gkd/*GKD-Mini-Plus.img.gz | head -1)
U=target/gkd/update
rm -rf "$U"
mkdir -p "$U/device_trees"

gunzip -c "$IMG" > "$TMP/gkdimg"
F="$TMP/gkdimg@@$((32768*512))"
for f in KERNEL KERNEL.md5 SYSTEM SYSTEM.md5 boot.scr; do
  mcopy -i "$F" "::/$f" "$U/"
done
mcopy -i "$F" "::/device_trees/rk3566-gkd-mini-plus.dtb" "$U/device_trees/"
(cd "$U" && sha256sum KERNEL SYSTEM boot.scr device_trees/rk3566-gkd-mini-plus.dtb > SHA256SUMS && cat SHA256SUMS)
