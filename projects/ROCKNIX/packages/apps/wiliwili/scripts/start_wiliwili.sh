#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# wiliwili (Bilibili client). Settings and login: /storage/.config/wiliwili.

. /etc/profile
set_kill set "wiliwili"

# GKD Mini Plus: the SDL mapping gives "a" to the bottom button (labelled B), and wiliwili
# confirms with "a". For wiliwili only, swap a/b so the button labelled A confirms and the
# on-screen hints match the labels. Mappings in SDL_GAMECONTROLLERCONFIG replace the db file ones.
if [ "${QUIRK_DEVICE}" = "GameKiddy GKD Mini Plus" ]; then
  DB="${SDL_GAMECONTROLLERCONFIG_FILE:-/storage/.config/SDL-GameControllerDB/gamecontrollerdb.txt}"
  if [ -f "${DB}" ]; then
    export SDL_GAMECONTROLLERCONFIG="$(grep ',retrogame_joypad,' "${DB}" | \
      sed -e 's/,a:b0,/,a:SWAP,/' -e 's/,b:b1,/,b:b0,/' -e 's/,a:SWAP,/,a:b1,/')"
  fi
fi

# wiliwili's own "auto" language is always Simplified Chinese on Linux. Follow the
# EmulationStation language instead, unless the language was changed in wiliwili itself:
# app_lang is set when it is unset, "auto", or still the value set here last time.
case "$(get_setting system.language)" in
  zh_TW*|zh_HK*) WILI_LANG=zh-Hant ;;
  zh*) WILI_LANG=zh-Hans ;;
  ja*) WILI_LANG=ja ;;
  ko*) WILI_LANG=ko ;;
  it*) WILI_LANG=it ;;
  *) WILI_LANG=en-US ;;
esac
python3 - /storage/.config/wiliwili/wiliwili_config.json "${WILI_LANG}" <<'EOF_PY'
import json, os, sys
cfg, lang = sys.argv[1], sys.argv[2]
mark = os.path.join(os.path.dirname(cfg), '.gkd-app-lang')
try:
    with open(cfg, encoding='utf-8') as f:
        data = json.load(f)
except (OSError, ValueError):
    sys.exit(0)     # first start: wiliwili writes its config itself, the next start follows
try:
    with open(mark) as f:
        last = f.read().strip()
except OSError:
    last = 'zh-Hans'    # wiliwili's default before this script set anything
setting = data.setdefault('setting', {})
current = setting.get('app_lang')
if current not in (None, 'auto', last) or current == lang:
    sys.exit(0)
setting['app_lang'] = lang
with open(cfg + '.gkd-tmp', 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
os.replace(cfg + '.gkd-tmp', cfg)
with open(mark, 'w') as f:
    f.write(lang)
EOF_PY

cd /storage
exec /usr/bin/wiliwili
