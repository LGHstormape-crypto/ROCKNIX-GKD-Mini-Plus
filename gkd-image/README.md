# ROCKNIX for GameKiddy GKD Mini Plus (`gkd-image`)

本分支是 **GameKiddy GKD Mini Plus**（RK3566 / 1 GB RAM / 640×480）的 ROCKNIX 自主适配分支，`gkd-image/` 负责将 ROCKNIX 通用 RK3566 镜像转换为可在 GKD Mini Plus 上安全启动的整卡镜像与增量升级包。

## ⚠️ 硬件安全红线（必读）

- **严禁使用 ROCKNIX 自带的 U-Boot 启动本机**：ROCKNIX 上游默认 U-Boot 会把电源管理芯片（RK809）电压域设错，存在损坏硬件或无限重启风险。
- 本机必须使用 **原厂 V5.3 引导区（`0x8000`..`16 MiB`，即第 64 扇区起共 32704 个扇区）** 配合 `boot.scr` 启动，且必须禁用 `extlinux/extlinux.conf`。

## 1. 准备原厂引导区（不随仓库分发）

`vendor-bootloader-0x8000.bin` 为原厂闭源二进制，不随源码仓库分发。构建前请自行从原厂 V5.3 TF 卡镜像中提取并校验 SHA-256：

```bash
dd if=<原厂V5.3整卡镜像.img> of=gkd-image/vendor-bootloader-0x8000.bin \
   bs=512 skip=64 count=32704 status=progress
sha256sum gkd-image/vendor-bootloader-0x8000.bin
```

预期 SHA-256：

```text
d513832c452658ff40eaebd33afb279545104397e94f5636cfb47e9c82a303b3
```

`gkd-mkimage.sh` 与 `verify.sh` 均会强制校验该哈希值，不匹配将直接中止。

## 2. 构建、清包与校验命令

在 ROCKNIX `distribution/` 目录下执行：

- **构建并生成 GKD 镜像及升级包**：
  ```bash
  DOCKER_EXTRA_OPTS="-e THREADCOUNT=4 -e CONCURRENCY_MAKE_LEVEL=8" make docker-RK3566
  gkd-image/gkd-mkimage.sh target/ROCKNIX-RK3566.aarch64-*-Generic.img.gz target/gkd
  gkd-image/extract-update.sh
  ```
- **精确清理单个包缓存（严禁对 `install_pkg/` 使用前缀通配符）**：
  ```bash
  # 先预览，确认不命中同名开头的兄弟包（如 rocknix-joypad）
  gkd-image/clean-pkg.sh --dry-run <pkg> [<pkg>...]
  gkd-image/clean-pkg.sh <pkg> [<pkg>...]
  ```
- **成品镜像校验（原厂引导区哈希、`boot.scr`、禁用 `extlinux.conf`、`rocknix-joypad.ko` 等）**：
  ```bash
  gkd-image/verify.sh
  ```

## 3. 仓库包含范围说明

- 本分支包含用于 GKD Mini Plus 的 **Broadcom BCM43430（AP6330）Wi-Fi/BT 固件**（`devices/RK3566/filesystem/usr/lib/kernel-overlays/base/lib/firmware/brcm/`）以及系统级 **PocketMZ（RPG Maker MV/MZ 运行时）薄启动器与 EmulationStation 集成接口**（`config/emulators/rpgmz.conf`、`packages/virtual/emulators/gkd/pocketmz*`、`es_features_pocketmz.cfg` 等）。
- 本仓库**不包含**任何游戏 ROM、BIOS 或原厂完整系统镜像。
