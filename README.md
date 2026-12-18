<img src="https://github.com/ROCKNIX/distribution/blob/next/distributions/ROCKNIX/logos/rocknix-logo.png?raw=yes" width=192>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;[![Latest Version](https://img.shields.io/github/release/LGHstormape-crypto/ROCKNIX-GKD-Mini-Plus.svg?color=FF5555&label=latest%20version&style=flat-square)](https://github.com/LGHstormape-crypto/ROCKNIX-GKD-Mini-Plus/releases/latest) [![Activity](https://img.shields.io/github/commit-activity/m/LGHstormape-crypto/ROCKNIX-GKD-Mini-Plus?color=FF5555&style=flat-square)](https://github.com/LGHstormape-crypto/ROCKNIX-GKD-Mini-Plus/commits/gkd-mini-plus) [![Discord Server](https://img.shields.io/discord/948029830325235753?color=FF5555&label=chat&style=flat-square)](https://discord.gg/seTxckZjJy)

---

> [!IMPORTANT]
> **GameKiddy GKD Mini Plus Fork**（RK3566 / Mali-G52 / 1 GB RAM / 640×480），基于上游 `ROCKNIX/distribution @ c445081a59518f37d9776e5412dd7b14910696f7`。
>
> **⚠️ 硬件安全红线**：**严禁使用 ROCKNIX 自带的 U-Boot 启动本机**（会错误配置 RK809 电压域），必须使用原厂 V5.3 引导区（`0x8000..16 MiB`）。**Releases 页面提供的 `.img.gz` 成品已内置原厂引导区，校验 SHA-256 后用 Rufus 直接写入系统卡即可开机。**

### GKD Mini Plus 分支核心亮点

- **硬件与系统完善**：ST7703 640×480 显示、PWM 震动、双摇杆方向修正、RK809 电量计 + 4 格电量 LED、原厂卡根目录与 `/roms/` 双布局自动兼容、`DeferredFolderScan` 开机提速（~55s → ~38s）、EmulationStation 完整中文化、假休眠与 30 分钟黑屏降频、WirePlumber 音频开机兜底及摇杆耳机孔喇叭开关（`F1 + 音量`）。
- **屏幕色温与 RGB 调色**：ES「系统设置 → 硬件 → 屏幕颜色」内置色温预设与 R/G/B 独立增益、实时预览及自定义预设保存，由 `gkd-colord`（`wlr-gamma-control-unstable-v1`）全局生效。
- **统一热键与特色应用**：`F1 + Select` 三语热键说明、`F1 + L3` 息屏听声音、`F1 + L1 + R1` 街机竖屏打飞机（TATE）模式、统一 `F2` 模拟器热键；支持 Flycast 中文版（DC/NAOMI 1.992 GHz 超频）、YabaSanshiro/Mupen64Plus 每游戏独立键位、ONScripter、PocketMZ（RPGMZ）与 `wiliwili`。
- **完整特性、热键速查表、色温设定、源码编译与引导区提取指南请见：[gkd-image/README.md](gkd-image/README.md)**；成品镜像下载请前往 **[Releases](https://github.com/LGHstormape-crypto/ROCKNIX-GKD-Mini-Plus/releases)**。
- **配套 PC / 手机管理工具（[GKD-Manager / 掌机管家](https://github.com/LGHstormape-crypto/GKD-Manager)）**：支持 GKD Mini Plus（ROCKNIX）WiFi / 读卡器存档自动备份与历史版本恢复、游戏与电脑游戏库传输（含 `rpgmaker`）、每游戏键位可视化编辑、WiFi 系统更新及局域网手机网页管理；便携版下载见 **[GKD-Manager Releases](https://github.com/LGHstormape-crypto/GKD-Manager/releases/latest)**。

---

ROCKNIX is an immutable Linux distribution for handheld gaming devices developed by a small community of enthusiasts.  Our goal is to produce an operating system that has the features and capabilities that we need, and to have fun as we develop it.

## Features

* ROCKNIX has a very active community of developers and users.
* Integrated cross-device local and remote network play.
* In-game touch support on supported devices.
* Fine grain control for battery life or performance.
* Includes support for playing Music and Video.
* Bluetooth audio and controller support.
* Support for HDMI audio and video out, and USB audio.
* Device to device and device to cloud sync with Syncthing and rclone.
* VPN support with Wireguard, Tailscale, and ZeroTier.
* Includes built-in support for scraping and retroachievements.

## Screenshots

<table>
  <tr>
    <td><img src="https://rocknix.org/_inc/images/screenshots/system-view.png"/></td>
    <td><img src="https://rocknix.org/_inc/images/screenshots/menu.png"/></td>
  </tr>
  <tr>
    <td><img src="https://rocknix.org/_inc/images/screenshots/gamelist-view-metadata-immersive.png"/></td>
    <td><img src="https://rocknix.org/_inc/images/screenshots/gamelist-view-no-metadata-immersive.png"/></td>
  </tr>
</table>

## Community

The ROCKNIX community utilizes Discord for discussion, if you would like to join us please use this link: [https://discord.gg/seTxckZjJy](https://discord.gg/seTxckZjJy)

## Licenses

**ROCKNIX** is a fork of [JELOS](https://github.com/JustEnoughLinuxOS/distribution/), all licenses apply and credit to the JELOS team. 

## Build Prerequisites

In order to build ROCKNIX for your device you will need to install a few software packages:
* `make`
* `gcc`
* `git`
* `sed`
* `unzip`
* `lzop`
* `wget`
* `xz`
* `bc`
* `g++`
* `diff`
* `libncurses5-dev`
* `bzip2`
* `gawk`
* `cmake`
* `xfonts-utils`
* `rsync`
* `patch`
* `gperf`
* `zstd`
* `lz4`
* `golang`
* `autoconf`
* `automake`
* `libtool`
* `gettext`
* `python3-pip`
* `perl`
