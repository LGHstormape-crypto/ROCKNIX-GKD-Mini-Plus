# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2024-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="portmaster"
PKG_VERSION="2026.09.13-0343"
PKG_SHA256="2afda49a51b5760c14fda0a12dc543694a6b6a4b4e9ae9d4e11659996382d80a"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/PortsMaster/PortMaster-GUI"
PKG_URL="${PKG_SITE}/releases/download/${PKG_VERSION}/PortMaster.zip"
PKG_DEPENDS_TARGET="toolchain rocknix-hotkey gamecontrollerdb oga_controls control-gen xmlstarlet list-guid gst-plugins-base zip fribidi"
PKG_LONGDESC="Portmaster - a simple tool that allows you to download various game ports"
PKG_TOOLCHAIN="manual"

# GKD: pinned to the exact commit (was raw/main: the content changes silently under the same URL,
# and the vdpau stub below matches this FFmpeg 4 build). Same bytes as the gkd33 image shipped.
COMPAT_URL="https://github.com/ROCKNIX/packages/raw/3381423a6c2024af303a0c06070894b7a4962187/compat.tar.gz"
COMPAT_SHA256="4eba88bf7fef74489fc7d113005aec5b335519a8901e776f7d6203bbcc58b791"

makeinstall_target() {
  export STRIP=true

  mkdir -p ${INSTALL}/usr/config/PortMaster
    cp -a ${PKG_DIR}/sources/* ${INSTALL}/usr/config/PortMaster
    chmod 0755 ${INSTALL}/usr/config/PortMaster/mapper.txt

  mkdir -p ${INSTALL}/usr/bin
    cp -a ${PKG_DIR}/scripts/* ${INSTALL}/usr/bin

  mkdir -p ${INSTALL}/usr/config/PortMaster/release
    curl -Lo ${INSTALL}/usr/config/PortMaster/release/PortMaster.zip ${PKG_URL}
    # GKD: this second download bypassed the framework's PKG_SHA256 check; verify it too.
    echo "${PKG_SHA256}  ${INSTALL}/usr/config/PortMaster/release/PortMaster.zip" | sha256sum -c -

  mkdir -p ${INSTALL}/usr/lib/compat
    curl -Lo ${PKG_BUILD}/compat.tar.gz ${COMPAT_URL}
    echo "${COMPAT_SHA256}  ${PKG_BUILD}/compat.tar.gz" | sha256sum -c -
    tar -xvf ${PKG_BUILD}/compat.tar.gz -C ${INSTALL}/usr/lib
    rm -rf ${INSTALL}/usr/lib/compat/libSDL2-2.0.so.0*

  # GKD: libraries the compat FFmpeg 4 (libvdpau.so.1) and the pango many ports bundle
  # (libfribidi.so.0) are linked against but ROCKNIX does not ship: without them ports such as
  # Aleph One (Marathon 1/2/Infinity) do not start. VDPAU is a stub (see gkd/vdpau-stub.c);
  # fribidi is ROCKNIX's own static build, linked into a shared library.
  ${TARGET_PREFIX}gcc -O2 -shared -fPIC -Wl,-soname,libvdpau.so.1 \
    -o ${INSTALL}/usr/lib/compat/libvdpau.so.1 ${PKG_DIR}/gkd/vdpau-stub.c
  ${TARGET_PREFIX}gcc -shared -Wl,--whole-archive -l:libfribidi.a \
    -Wl,--no-whole-archive -Wl,-soname,libfribidi.so.0 -o ${INSTALL}/usr/lib/compat/libfribidi.so.0
}
