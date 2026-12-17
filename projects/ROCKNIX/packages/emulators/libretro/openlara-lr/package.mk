# SPDX-License-Identifier: GPL-2.0
# GameKiddy GKD Mini Plus: OpenLara (Tomb Raider 1/2 engine) as a libretro core.

PKG_NAME="openlara-lr"
PKG_VERSION="e4ce52edec5a9a6ad22b69d08c687bf070e68876"
PKG_SHA256="2b39531cfa844b00f904f31b4eb98adb15937049be486a2ebd32964b52b22f9b"
PKG_LICENSE="BSD-2-Clause"
PKG_SITE="https://github.com/libretro/OpenLara"
PKG_URL="${PKG_SITE}/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain ${OPENGLES}"
PKG_LONGDESC="OpenLara: classic Tomb Raider open-source engine (libretro core)."
PKG_TOOLCHAIN="make"

PKG_MAKE_OPTS_TARGET="-C src/platform/libretro platform=unix GLES=1 GLES3=1"

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/lib/libretro
    cp -a src/platform/libretro/openlara_libretro.so ${INSTALL}/usr/lib/libretro
}
