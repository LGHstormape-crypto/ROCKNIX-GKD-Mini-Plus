# SPDX-License-Identifier: GPL-2.0

PKG_NAME="gkd-color"
PKG_VERSION=""
PKG_LICENSE="GPL"
PKG_DEPENDS_TARGET="toolchain wayland systemd"
PKG_SITE=""
PKG_URL=""
PKG_LONGDESC="System-wide screen colour (temperature/RGB gain) via wlr-gamma-control"
PKG_TOOLCHAIN="manual"

make_target() {
  XML=${PKG_DIR}/sources/wlr-gamma-control-unstable-v1.xml
  ${TOOLCHAIN}/bin/wayland-scanner client-header ${XML} wlr-gamma-control-unstable-v1-client-protocol.h
  ${TOOLCHAIN}/bin/wayland-scanner private-code ${XML} wlr-gamma-control-unstable-v1-protocol.c
  ${CC} -std=gnu99 -Wall -Wextra -O2 -I. ${PKG_DIR}/sources/gkd-colord.c \
    wlr-gamma-control-unstable-v1-protocol.c -o gkd-colord -lwayland-client -lm
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/bin
  cp gkd-colord ${INSTALL}/usr/bin/gkd-colord
  cp ${PKG_DIR}/sources/gkd-color ${INSTALL}/usr/bin/gkd-color
  chmod 0755 ${INSTALL}/usr/bin/gkd-colord ${INSTALL}/usr/bin/gkd-color
  mkdir -p ${INSTALL}/usr/share/gkd-color
  cp ${PKG_DIR}/sources/color-test.png ${INSTALL}/usr/share/gkd-color/color-test.png
}

post_install() {
  enable_service gkd-color.service
}
