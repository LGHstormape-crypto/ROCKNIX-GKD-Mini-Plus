# ROCKNIX for GameKiddy GKD Mini Plus (`gkd-image`)

本分支是 **GameKiddy GKD Mini Plus**（RK3566 / Mali-G52 / 1 GB RAM / 640×480）的 ROCKNIX 自主适配分支（基于上游 `ROCKNIX/distribution @ c445081a59518f37d9776e5412dd7b14910696f7`）。

> **⚠️ 硬件安全红线（必读）**
> - **严禁使用 ROCKNIX 自带的 U-Boot 启动本机**：ROCKNIX 上游默认 U-Boot 会把电源管理芯片（RK809）电压域设错，存在损坏硬件或无限重启风险。
> - 本机必须使用 **原厂 V5.3 引导区（`0x8000`..`16 MiB`，第 64 扇区起共 32704 个扇区）** 配合 `boot.scr` 启动，并禁用 `extlinux/extlinux.conf`。
> - **Releases 中的成品 `.img.gz` 已内置原厂引导区**，下载校验后用 Rufus 直接写入系统卡即可安全开机。

---

## 1. 核心硬件与系统特性

| 模块 | 适配与优化说明 |
| --- | --- |
| **显示与背光** | Sitronix ST7703 MIPI-DSI（640×480，RGB888），PWM 背光分级调节，`F2 + 音量键` 随时调亮度 |
| **手柄与震动** | `rocknix-joypad` 移植原厂 PWM 震动（`0001-add-pwm-rumble.patch`）、修正双摇杆通道顺序与方向反转（`RX,RY,X,Y`），支持机身侧键 `L3`/`R3` 与 `F1`/`F2` |
| **电源与电量灯** | RK809 电量计完整校准（`2006`/`2008` 补丁）+ BQ25890 充电芯片适配；`gkd-leds` 驱动 4 格电量 LED（放电分段指示、低于 10% 首灯闪烁、充电动态跑马） |
| **存储与游戏卡** | 支持原厂卡根目录与标准 `/roms/` 双布局自动兼容（`automount` + `DEVICE_GAMES_CARD_ROOT="auto"`），内核启用 FAT UTF-8 长文件名 |
| **休眠与省电** | 电源键短按假休眠（关屏、屏蔽按键、冻结游戏、降频，再按恢复；长按强制关机）；黑屏 30 分钟后 `gkd-idle` 自动降频，电量低于 15% 且未充电自动休眠 |
| **开机与前端** | EmulationStation `DeferredFolderScan` 延迟目录扫描（开机时间从 ~55s 降至 ~38s）；完整简体中文界面与选项翻译（`zh_CN.po` + `0102` 补丁）；`emustation`/`essway` |
| **网络与音频** | Broadcom BCM43430（AP6330）Wi-Fi/蓝牙固件；机身耳机孔自动切换 + 摇杆耳机孔手动喇叭开关（`F1 + 音量-/+`）；`050-audio_path` 开机 WirePlumber `Dummy Output` 自动兜底恢复 |

---

## 2. 屏幕颜色与色温设定

在 EmulationStation **「系统设置 → 硬件 → 屏幕颜色」**（`0106-gkd-screen-color.patch`）中可直接调节显示色彩：

- **内置色温预设**：`original`（6500K）、`cool`（7500K）、`warm1`（6000K）、`warm2`（5500K）、`warm3`（5000K）、`warm4`（4500K）。
- **精细调节与自定义预设**：支持色温（1000K–10000K）与 **R / G / B 独立增益（0–100%）**，调节时**实时防抖预览**，支持保存或删除最多 20 组用户预设（`/storage/.config/gkd/color-presets`）。
- **系统级生效**：ES 将参数写入 `system.cfg` 并调用 `gkd-color`，由守护进程 `gkd-colord` 通过 Wayland 协议 `wlr-gamma-control-unstable-v1` 在合成器层面全局生效（所有模拟器与应用同步生效）。

---

## 3. 热键速查表

### 3.1 全局热键（随时可用）

| 组合键 | 功能 |
| --- | --- |
| `F1 + Select`（先按住 `F1`） | 打开 / 关闭本机三语热键说明 |
| `F1 + L3`（机身左侧键） | 关闭 / 打开屏幕，声音照常（听音乐 / `wiliwili` 听声用；程序退出自动亮屏） |
| `音量键` | 调节音量 |
| `F2 + 音量键` | 调节屏幕亮度 |
| `F1 + 音量-` / `F1 + 音量+` | 关闭机身喇叭（使用摇杆模块耳机孔时） / 喇叭恢复自动 |
| `F2 + F1 + 音量+` / `音量-` | 打开 / 关闭 Wi-Fi |
| `电源键短按` / `长按` | 休眠（游戏暂停，再按唤醒） / 强制关机 |

### 3.2 游戏中 `L1` 组合与竖屏打飞机模式

| 组合键 | 功能 |
| --- | --- |
| `L1 + Select + Start` | 强制退出当前游戏 |
| `L1 + A` | 截图 |
| `L1 + X` | 打开游戏攻略（读取游戏旁同名 `.txt`，无攻略时显示平台说明） |
| `L1 + Y` | 显示 / 隐藏 MangoHud 性能信息（需在设置开启且使用 `panfrost` 驱动） |
| `F1 + L1 + R1`（街机中同时按住） | **竖屏打飞机（TATE）模式 开 / 关**：画面逆时针旋转 90°（机身左朝上竖持），方向键与左摇杆自动随方向旋转，侧键 `L3`/`R3` 映射为 `A`/`B`（按住 `F2` 时仍保留读/存档），退出游戏自动恢复 |

### 3.3 统一 `F2` 模拟器热键与各平台差异

> RetroArch、PPSSPP、Flycast（DC/NAOMI）、Mupen64Plus 统一使用 `F2` 组合键：
> - `F2 + F1`：模拟器菜单　|　`F2 + Start`：退出游戏　|　`F2 + Select`：重启游戏
> - `F2 + L3` / `R3`：即时存档 / 读档　|　`F2 + 左 / 右`：切换存档槽位
> - `F2 + L1`：慢动作开关　|　`F2 + R1`：按住快进　|　`F2 + A`：暂停　|　`F2 + X`：截图　|　`F2 + Y`：帧率　|　`F2 + 上 / 下`：音量

- **PSP（PPSSPP 独立版）**：无 `F2 + A`、`F2 + Y`、`F2 + 上/下`（菜单内可暂停）；慢动作固定半速；菜单内 `A` 确定、`B` 返回。
- **DC（Flycast 独立版）**：单按 `Select` 也可打开菜单；无 `F2 + Select`、`F2 + L1`、`F2 + Y`、`F2 + 上/下`。
- **NAOMI 街机（Flycast）**：`Select` 投币、`Start` 开始；**驾驶类游戏**（18 轮大卡车、疯狂出租车、Jambo! Safari、Wave Runner GP）已预设左摇杆方向盘、右摇杆线性油门/刹车、`R2`/`L2` 满踩及换挡/视角按键。
- **N64（Mupen64Plus 独立版）**：无 `F2 + F1` 菜单、`F2 + L1`、`F2 + Y`；`F2 + 左` 无效，仅支持 `F2 + 右` 往后切换槽位。
- **土星（YabaSanshiro 独立版）**：不适用上述 `F2` 热键；单按 `Select` 打开模拟器菜单，`L1 + Select + Start` 强制退出。
- **DOSBox Pure**：右摇杆移动鼠标，`L1`/`R1`/`X` 为左/右/中键，`L2`/`R2` 调鼠标速度，`Start` 回车、`Select` Esc、`B`/`A`/`Y` 对应 `Ctrl`/`Alt`/`Shift`。
- **RPG Maker MV/MZ（RPGMZ / PocketMZ）**：`A` 确定、`B`/`Start` 取消菜单、`Y`/`Select` 冲刺、`右摇杆` 虚拟鼠标（`R3` 左键、`L3` 右键）；`F2 + F1` 打开 PocketMZ 菜单，`F2 + L3`/`R3` 打开游戏内存/读档画面，`F2 + Select` 回标题，`F2 + R1` 3 倍快进（无 `F2 + 左/右`）。

---

## 4. 模拟器与特色应用

- **RetroArch**：覆盖主流主机/掌机核心，并为 PC-98（Neko Project II kai）、MSX（blueMSX）、DOS（DOSBox Pure）提供完整手柄-键盘混合映射支持；无摇杆老主机自动支持左摇杆代十字键，PS1 支持 DualShock 自动切回。
- **Flycast 独立版**：DC/NAOMI 默认启用 1.992 GHz Turbo OPP、轻量渲染参数与较高音频缓冲抗爆音（`045-dreamcast`），内置完整简体中文 UI（`flycast-sa/i18n/zh_CN.po`）。
- **独立模拟器每游戏键位**：YabaSanshiro（土星）与 Mupen64Plus（N64）支持按游戏文件名加载独立键位配置（`/storage/.config/{yabasanshiro,mupen64plus}/keymaps/`）。
- **ONScripter 与 RPGMZ（PocketMZ）**：支持常规目录版 ONScripter（`onsyuri`）；镜像在 `virtual/emulators` 中集成 PocketMZ 薄启动器与 ES 系统/高级设置配置（`es_features_pocketmz.cfg`、`pocketmz-hotkeys.py`）。
- **`wiliwili`（B 站客户端）**：位于「工具」分类，支持 `A` 确定、`B` 返回、`X` 刷新、`Y` 搜索、`Start` 切换清晰度、`F1 + L3` 息屏听声音、`L1 + Select + Start` 强制退出。

---

## 5. 刷机与源码编译说明

### 5.1 使用 Release 成品刷卡（推荐）
1. 前往本仓库 **Releases** 下载最新的 `*-GKD-Mini-Plus.img.gz` 与 `.sha256`（已内置原厂引导区）。
2. 校验 SHA-256 一致后，使用 **Rufus**（或同类写盘工具）将 `.img.gz` 直接整卡写入 TF 卡，插卡开机即可自动扩容 `/storage` 分区。

### 5.2 自行源码编译
1. **提取原厂引导区**（`vendor-bootloader-0x8000.bin` 为原厂闭源二进制，不随源码仓库分发；可从原厂 V5.3 镜像或本仓库 Release 成品镜像中提取）：
   ```bash
   dd if=<原厂V5.3或Release解压镜像.img> of=gkd-image/vendor-bootloader-0x8000.bin \
      bs=512 skip=64 count=32704 status=progress
   sha256sum gkd-image/vendor-bootloader-0x8000.bin
   # 预期 SHA-256：d513832c452658ff40eaebd33afb279545104397e94f5636cfb47e9c82a303b3
   ```
2. **构建与镜像打包**（在 ROCKNIX `distribution/` 目录执行）：
   ```bash
   DOCKER_EXTRA_OPTS="-e THREADCOUNT=4 -e CONCURRENCY_MAKE_LEVEL=8" make docker-RK3566
   gkd-image/gkd-mkimage.sh target/ROCKNIX-RK3566.aarch64-*-Generic.img.gz target/gkd
   gkd-image/extract-update.sh
   ```
3. **精确清理单包与成品校验**：
   ```bash
   gkd-image/clean-pkg.sh --dry-run <pkg> [<pkg>...]   # 严禁对 install_pkg/ 使用前缀通配符
   gkd-image/clean-pkg.sh <pkg> [<pkg>...]
   gkd-image/verify.sh
   ```

---

## 6. 配套 PC / 手机端管理工具（GKD-Manager）

- **仓库主页**：[https://github.com/LGHstormape-crypto/GKD-Manager](https://github.com/LGHstormape-crypto/GKD-Manager)
- **Windows 便携版下载**：[https://github.com/LGHstormape-crypto/GKD-Manager/releases/latest](https://github.com/LGHstormape-crypto/GKD-Manager/releases/latest)
- **配套能力**：支持 GKD Mini Plus（ROCKNIX）WiFi / 读卡器存档自动备份与历史版本恢复、游戏与电脑游戏库挑传（含 `rpgmaker`）、Flycast / RetroArch / YabaSanshiro / Mupen64Plus 每游戏键位可视化编辑、WiFi 系统更新以及局域网手机浏览器管理。

---

## 7. 范围与免责声明

- 本仓库包含 Broadcom BCM43430 Wi-Fi/BT 固件（`devices/RK3566/filesystem/usr/lib/kernel-overlays/base/lib/firmware/brcm/`）与系统级 PocketMZ 启动器集成接口。
- **本仓库不包含任何游戏 ROM、模拟器 BIOS 或原厂完整系统镜像。**
