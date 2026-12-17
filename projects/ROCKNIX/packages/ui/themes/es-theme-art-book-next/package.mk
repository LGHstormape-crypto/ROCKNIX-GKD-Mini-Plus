# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2024-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="es-theme-art-book-next"
PKG_VERSION="9a50ef366e750aabfab29e6915a2867607212971"
PKG_SHA256="7ee1e93f2c4e4f7385b78680ecfa3828acf12bc616e2111d23cc66a524231125"
PKG_LICENSE="CUSTOM"
PKG_SITE="https://github.com/anthonycaccese/art-book-next-es"
PKG_URL="https://github.com/anthonycaccese/art-book-next-es/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain noto-sans-cjk"
PKG_LONGDESC="Art Book Next"
PKG_TOOLCHAIN="manual"

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/share/themes/${PKG_NAME}
    cp -rf * ${INSTALL}/usr/share/themes/${PKG_NAME}
    # GKD (640x480): the system artwork is 454x1080, decoded at full size every time ES loads it
    # (start, and again after each game). Same images shrunk to 480 px tall (gkd/shrink_theme.py,
    # made from this PKG_VERSION): returning from a game ~0.7 s faster, no visible difference.
    if [ -f "${PKG_DIR}/gkd/shrunk-480.tar" ]; then
      tar -xf ${PKG_DIR}/gkd/shrunk-480.tar -C ${INSTALL}/usr/share/themes/${PKG_NAME}
    fi
    # GKD: artwork for the RPGMZ system (PocketMZ, RPG Maker MV/MZ): party portraits from a
    # screenshot of 救済の魔女メモワールと精神迷宮 (ミゼレーレノービス, RPG Maker MZ), already
    # 480 px tall. No logo SVG (the game list keeps its text header): on the system view the name
    # is a title picture (gkd/rpgmz-title.png, image element gkd/system-logo-rpgmz.xml, inserted
    # after the system-name text, which skips rpgmz), higher up than the other systems' names so
    # it does not cover the first portrait.
    cp ${PKG_DIR}/gkd/rpgmz.png ${INSTALL}/usr/share/themes/${PKG_NAME}/_inc/systems/artwork-default/rpgmz.png
    cp ${PKG_DIR}/gkd/rpgmz-title.png ${INSTALL}/usr/share/themes/${PKG_NAME}/_inc/systems/logos/rpgmz-title.png
    sed -i -e '/<text name="system-name" extra="true">/,/^      <\/text>/{' \
           -e 's|</visible>| \&amp;\&amp; {system:theme} != "rpgmz"</visible>|' \
           -e '/^      <\/text>/r '"${PKG_DIR}/gkd/system-logo-rpgmz.xml" \
           -e '}' ${INSTALL}/usr/share/themes/${PKG_NAME}/theme.xml
    # GKD: ES start splash. start_es.sh passes --splash-image (the device's quirk picture); the
    # theme's default splash parks that image off-screen at 1,1 and puts the progress bar over its
    # middle. Centre the picture, move the progress bar and its label to the bottom.
    sed -i -e '/splash-screen:default" name="background"/,/<\/image>/{s|<origin>0 0</origin>|<origin>0.5 0.5</origin>|;s|<pos>1 1</pos>|<pos>0.5 0.5</pos><maxSize>1 1</maxSize>|}' \
           -e '/<image name="progressbar">/,/<\/image>/s|<pos>0.5 0.5</pos>|<pos>0.5 0.83</pos>|' \
           -e '/<text name="label">/,/<\/text>/s|<pos>0.5 0.6</pos>|<pos>0.5 0.88</pos>|' \
           ${INSTALL}/usr/share/themes/${PKG_NAME}/splash.xml
    rm -rf ${INSTALL}/usr/share/themes/${PKG_NAME}/_inc/systems/{artwork-circuit,artwork-classic,artwork-nintendont,artwork-noir,artwork-outline}
    sed -i '/<include name="\(noir\|nintendont\|circuit\|outline\)"/d' ${INSTALL}/usr/share/themes/${PKG_NAME}/theme.xml
    sed -i '/<\/theme>/i\
   <variables lang="zh" ifSubset="fonts:default|custom">\
      <fontBold>/usr/share/fonts/truetype/noto-cjk/NotoSansCJKsc-Regular.otf</fontBold>\
      <fontRegular>/usr/share/fonts/truetype/noto-cjk/NotoSansCJKsc-Regular.otf</fontRegular>\
      <fontLight>/usr/share/fonts/truetype/noto-cjk/NotoSansCJKsc-Regular.otf</fontLight>\
      <fontLogo>/usr/share/fonts/truetype/noto-cjk/NotoSansCJKsc-Regular.otf</fontLogo>\
   </variables>' ${INSTALL}/usr/share/themes/${PKG_NAME}/fonts.xml
}
