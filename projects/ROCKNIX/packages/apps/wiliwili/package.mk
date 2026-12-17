# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="wiliwili"
PKG_VERSION="88e5876bea9502d06f46a8656e3530684d3aaf7d" # v1.6.0
PKG_LICENSE="GPL-3.0"
PKG_SITE="https://github.com/xfangfang/wiliwili"
PKG_URL="${PKG_SITE}.git"
PKG_DEPENDS_TARGET="toolchain SDL2 mpv curl libwebp openssl"
PKG_LONGDESC="wiliwili: third-party Bilibili client (borealis UI), built natively: SDL2 window/input on Wayland, OpenGL ES 3, system libmpv."
PKG_TOOLCHAIN="cmake"

PKG_CMAKE_OPTS_TARGET="-DPLATFORM_DESKTOP=ON \
                       -DUSE_SDL2=ON \
                       -DUSE_SYSTEM_SDL2=ON \
                       -DUSE_GLES3=ON \
                       -DUSE_SYSTEM_CURL=ON \
                       -DCUSTOM_RESOURCES_DIR=/usr/share/wiliwili \
                       -DCMAKE_BUILD_TYPE=Release"

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/bin ${INSTALL}/usr/share/wiliwili ${INSTALL}/usr/config/modules
  cp -a ${PKG_BUILD}/.${TARGET_NAME}/wiliwili ${INSTALL}/usr/bin/
  cp -a ${PKG_BUILD}/resources ${INSTALL}/usr/share/wiliwili/
  cp -a ${PKG_DIR}/scripts/start_wiliwili.sh ${INSTALL}/usr/bin/
  cp -a "${PKG_DIR}/scripts/Start wiliwili.sh" ${INSTALL}/usr/config/modules/
  # Tools list picture; the entry (name, description) is in misc/modules/sources/gamelist.xml
  mkdir -p ${INSTALL}/usr/config/modules/images
  cp -a ${PKG_DIR}/images/wiliwili.png ${INSTALL}/usr/config/modules/images/
  chmod 0755 ${INSTALL}/usr/bin/wiliwili ${INSTALL}/usr/bin/start_wiliwili.sh \
             "${INSTALL}/usr/config/modules/Start wiliwili.sh"
}
