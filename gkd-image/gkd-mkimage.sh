#!/bin/bash
# Turn a ROCKNIX RK3566 image into a GameKiddy GKD Mini Plus image:
#  - replace 0x8000..16 MiB (ROCKNIX U-Boot) with the vendor V5.3 bootloader region. ROCKNIX's
#    U-Boot programs RK817 rail voltages that are wrong for this board's RK809 - never boot it here;
#  - add boot.scr (loads device_trees/rk3566-gkd-mini-plus.dtb) and disable extlinux.conf,
#    which the vendor U-Boot would otherwise try first.
# usage: gkd-mkimage.sh <ROCKNIX-RK3566...img.gz> <out-dir>   (run where mtools exists)
set -euo pipefail
HERE=$(dirname "$(readlink -f "$0")")
SRC=$1
OUT=$2
BLOB=${HERE}/vendor-bootloader-0x8000.bin
BLOB_SHA=d513832c452658ff40eaebd33afb279545104397e94f5636cfb47e9c82a303b3

# mtools: the ROCKNIX build ships one in its toolchain (run from the distribution dir).
command -v mcopy >/dev/null || PATH=${PATH}:$(ls -d "${PWD}"/build.*/toolchain/bin | head -1)
export MTOOLS_SKIP_CHECK=1

echo "${BLOB_SHA}  ${BLOB}" | sha256sum -c -
mkdir -p "${OUT}"
NAME=$(basename "${SRC}" .img.gz | sed 's/-Generic$//')-GKD-Mini-Plus
IMG=${OUT}/${NAME}.img
gunzip -c "${SRC}" > "${IMG}"

# Partition 1 (FAT) must start at 16 MiB, past the bootloader region.
P1_START=$(python3 - "${IMG}" <<'PY'
import struct, sys
with open(sys.argv[1], 'rb') as f:
    f.seek(512)
    hdr = f.read(92)
    assert hdr[:8] == b'EFI PART', 'no GPT'
    f.seek(struct.unpack_from('<Q', hdr, 72)[0] * 512)        # partition entry array LBA
    print(struct.unpack_from('<Q', f.read(128), 32)[0])     # first entry: starting LBA
PY
)
[ "${P1_START}" -eq 32768 ] || { echo "unexpected partition 1 start ${P1_START}"; exit 1; }

dd if="${BLOB}" of="${IMG}" bs=512 seek=64 conv=notrunc status=none

FAT="${IMG}@@$((P1_START * 512))"
mcopy -o -i "${FAT}" "${HERE}/boot.scr" ::/boot.scr
if mdir -i "${FAT}" ::/extlinux/extlinux.conf >/dev/null 2>&1; then
  mren -i "${FAT}" ::/extlinux/extlinux.conf ::/extlinux/extlinux.conf.off
fi
mdir -i "${FAT}" ::/device_trees/rk3566-gkd-mini-plus.dtb >/dev/null \
  || { echo "rk3566-gkd-mini-plus.dtb missing from the image"; exit 1; }

gzip -f "${IMG}"
(cd "${OUT}" && sha256sum "${NAME}.img.gz" > "${NAME}.img.gz.sha256")
echo "done: ${IMG}.gz"
