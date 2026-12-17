# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="onsyuri-lr"
PKG_VERSION="46c07d2ece7350b0543428962cc9df58eb5496d5"
PKG_LICENSE="GPL-2.0-or-later"
PKG_SITE="https://github.com/YuriSizuku/OnscripterYuri"
PKG_URL="${PKG_SITE}.git"
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="ONScripter Yuri (NScripter visual novel engine) libretro core. SDL2, SDL2_image/mixer/ttf, bzip2 and lua come from its own submodules and are linked in statically."
PKG_BUILD_FLAGS="+pic"
PKG_TOOLCHAIN="cmake"

configure_package() {
  PKG_CMAKE_SCRIPT="${PKG_BUILD}/src/onsyuri_libretro/CMakeLists.txt"
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/lib/libretro
    cp -a ${PKG_BUILD}/.${TARGET_NAME}/onsyuri_libretro.so ${INSTALL}/usr/lib/libretro
}
