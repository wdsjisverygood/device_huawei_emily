# 华为 P20 (emily) · Pixel Experience 13 非官方移植

华为 P20 国行（EML-AL00，代号 emily，麒麟 970）用的 PE13 设备树和兼容层，按 PE13 官方设备树的结构写，
底包是 EMUI 9.1.0.312，内核固定用 4.9 的 root 内核（BakaSU + SUSFS）。
非官方版本，和 Google、Pixel Experience 团队、华为都没有关系。

- 系统构建者：是小雫喵（tft246hd，GitHub：[@wdsjisverygood](https://github.com/wdsjisverygood)）
- 构建过程由 DeepSeek 辅助
- 底包：EMUI 9.1.0.312（EML-AL00）的 vendor / odm 分区
- 内核：Linux 4.9.148 预编译 root 内核（BakaSU + SUSFS v2.3.0），源码在
  [BakaSU-for-Kirin-970](https://github.com/wdsjisverygood/BakaSU-for-Kirin-970)，
  设备树里用的是 `prebuilts/Image.gz`
- recovery：PixelExperience 官方 AOSP recovery（`TARGET_USES_AOSP_RECOVERY := true`）
- 签名：testkey，不是官方安全签名，只适合自用和测试

## 仓库内容

```
device/huawei/emily/    设备树（AndroidProducts.mk、aosp_emily.mk、BoardConfig.mk、device.mk、overlay、rootdir 等）
device/huawei/compat/   麒麟平台的 HAL 兼容层（音频、蓝牙、指纹、触摸、RIL 等）
device/huawei/emily/extract-files.sh  调用 vendor 树里提取脚本的入口
patches/                对 PE13 源码树本身的补丁（编译前手动打上）
```

vendor 树（makefile、`Android.bp`、提取脚本、`overrides/`、`proprietary-files.txt`）在单独仓库：
https://github.com/wdsjisverygood/vendor_huawei_emily ，放到源码树的 `vendor/huawei/emily/`，里面只有 makefile、提取脚本和 `proprietary-files.txt`，不含任何 blob。

`patches/` 里是 6 个补丁，改的是 PE13 源码树里不在设备树范围内的文件：

- `0001` check_elf_file.py、`0002` fileslist_util.py：Python 3 兼容修复
- `0003` check_target_files_vintf.py：跳过 OTA 打包时的 VINTF 检查
- `0004` interface_utils.cpp：缺少的 HIDL 接口不直接判死
- `0005` property_contexts、`0006` vendor file_contexts：补上华为 vendor 属性的 SELinux 上下文

在源码树根目录执行 `patch -p1 < patches/000X-xxx.patch` 即可（或者 `git apply`）。

## 编译

1. 同步 Pixel Experience 13 源码树。
2. 把本仓库放到 `device/huawei/emily/`，vendor 树放到 `vendor/huawei/emily/`，内核源码放到
   `kernel/huawei/kirin970/`（只会用到它的 UAPI 头文件给 `generated_kernel_headers`，boot 镜像本身
   还是用预编译的 `prebuilts/Image.gz`）：

   ```bash
   git clone https://github.com/wdsjisverygood/device_huawei_emily.git -b thirteen-plus device/huawei/emily
   git clone https://github.com/wdsjisverygood/vendor_huawei_emily.git -b thirteen-plus vendor/huawei/emily
   git clone https://github.com/wdsjisverygood/BakaSU-for-Kirin-970.git -b main kernel/huawei/kirin970
   ```

3. 从你自己的固件提取全部 blob（vendor/odm、相机、原厂相机 App），两个仓库都不带 blob：

   ```bash
   ./vendor/huawei/emily/extract-files.sh /path/to/update_full_base.zip
   ```

   固件用 EMUI 9.1.0.312 国行 EML-AL00 的 `update_full_base.zip`（固件包版权归华为，仓库和发布页都不提供，请自己从官方渠道拿）。脚本从
   `UPDATE.APP` 里拿出 VENDOR / ODM / PRODUCT / SYSTEM 镜像，转成 raw 后用 `debugfs` 把 vendor / odm blob 导出到
   `vendor/huawei/emily/proprietary/`，把 `/etc/vintf` 清单导出到 `vendor/huawei/emily/vintf/`，还会把原厂相机 App、
   EMUI 相机库和 `hwpostcamera.jar` 提取到 `vendor/huawei/emily/system/`。
4. 编译：

   ```bash
   lunch aosp_emily-userdebug
   m bacon
   ```

   产物在 `out/target/product/emily/`。

## 设备树说明

- 产品名 `aosp_emily`，`AndroidProducts.mk` 提供 user / userdebug / eng 三个 lunch 选项
- 内核固定 4.9：`BoardConfig.mk` 里 `TARGET_PREBUILT_KERNEL := device/huawei/emily/prebuilts/Image.gz`，
  就是 `BakaSU-for-Kirin-970` 仓库里那个 4.9.148 root 内核
- 分区按 EMUI 9.1.0.312（EML-AL00）来：A-only、动态分区（super 里放 odm / product / system / system_ext / vendor），
  metadata 放在 system
- recovery 用 PE 官方的 AOSP recovery（`TARGET_USES_AOSP_RECOVERY := true`），构建出来就是 `recovery.img`
- 预装 BakaSU 4.2.0-rc3 作为 root 管理器（APK 来自 Baka-SU/BakaSU，GPL-3.0，
  许可文件在 `prebuilts/BakaSU/`）。注意：预装 root 会让银行、支付、检测类 App 报环境异常。
- 跳过 OTA 打包时的 VINTF 兼容性检查：EMUI 9 的 vendor HAL 版本比较老，过不了 FCM
  level 5 的检查，而 Android 13 的 init 在运行时不做这个检查，所以能正常开机。
- `vendor.prop`、`init.kirin970.rc` 里加了一些性能和省电相关的调参，4G / 6G 内存通用。

## 已知问题

- 用 testkey 签名
- 没有面部解锁（vendor 不支持）
- VINTF / CTS 过不了
- 没做完整的功能测试，有问题欢迎反馈

## 致谢

- Pixel Experience、AOSP、LineageOS：ROM 基础、设备树模板和 compat 层
- Baka-SU/BakaSU、tiann/KernelSU：root 方案
- simonpunk/susfs4ksu：SUSFS 补丁
- Surdu Petru 和 LineageOS 的华为 P20 Pro（charlotte）设备树：参考模板
- 华为 EMUI 9.1 固件：vendor / odm blobs 的来源（版权归华为）
- DeepSeek：辅助构建

## 许可

仓库里的代码沿用上游许可证，设备树文件头为 Apache-2.0（见 `LICENSE`）。
从 EMUI 固件提取的 blobs 版权归华为，不在本仓库内。

---

# Huawei P20 (emily) · Unofficial Pixel Experience 13 port

Device tree and compatibility layer for the Huawei P20 China variant (EML-AL00, codename
emily, Kirin 970) on Pixel Experience 13, laid out like the official PE13 device trees.
Base firmware is EMUI 9.1.0.312 and the kernel is pinned to the prebuilt Linux 4.9 root
kernel (BakaSU + SUSFS). Unofficial build — not affiliated with Google, the Pixel
Experience team or Huawei.

- Maintainer: 是小雫喵 / tft246hd (GitHub: [@wdsjisverygood](https://github.com/wdsjisverygood))
- Build process assisted by DeepSeek
- Base firmware: EMUI 9.1.0.312 (EML-AL00) vendor / odm partitions
- Kernel: prebuilt Linux 4.9.148 root kernel (BakaSU + SUSFS v2.3.0), source in
  [BakaSU-for-Kirin-970](https://github.com/wdsjisverygood/BakaSU-for-Kirin-970),
  shipped in the tree as `prebuilts/Image.gz`
- Recovery: PixelExperience AOSP recovery (`TARGET_USES_AOSP_RECOVERY := true`)
- Signed with testkeys — not a production security signature, for personal use and testing only

## Layout

```
device/huawei/emily/    device tree (AndroidProducts.mk, aosp_emily.mk, BoardConfig.mk, device.mk, overlays, rootdir, ...)
device/huawei/compat/   HAL compatibility layer for Kirin (audio, bluetooth, fingerprint, touch, RIL, ...)
device/huawei/emily/extract-files.sh  wrapper that calls the vendor tree's extract-files.sh
patches/                patches for the PE13 source tree itself (apply before building)
```

The vendor tree (makefiles, `Android.bp`, extraction scripts, `overrides/` and `proprietary-files.txt`)
lives in a separate repository and goes to `vendor/huawei/emily/`:
https://github.com/wdsjisverygood/vendor_huawei_emily — it holds only makefiles, extraction scripts and a blob path list, no blobs.

`patches/` holds six patches for files in the PE13 tree outside the device tree:

- `0001` check_elf_file.py, `0002` fileslist_util.py — Python 3 fixes
- `0003` check_target_files_vintf.py — skip the VINTF check when packaging the OTA
- `0004` interface_utils.cpp — do not fail hard on missing HIDL interfaces
- `0005` property_contexts, `0006` vendor file_contexts — SELinux contexts for Huawei vendor properties

Apply them from the source tree root with `patch -p1 < patches/000X-xxx.patch` (or `git apply`).

## Building

1. Sync a Pixel Experience 13 source tree.
2. Clone this repo to `device/huawei/emily/`, the vendor tree to `vendor/huawei/emily/`, and the
   kernel source to `kernel/huawei/kirin970/` (only its UAPI headers are used for
   `generated_kernel_headers`; the boot image itself uses the prebuilt `prebuilts/Image.gz`):

   ```bash
   git clone https://github.com/wdsjisverygood/device_huawei_emily.git -b thirteen-plus device/huawei/emily
   git clone https://github.com/wdsjisverygood/vendor_huawei_emily.git -b thirteen-plus vendor/huawei/emily
   git clone https://github.com/wdsjisverygood/BakaSU-for-Kirin-970.git -b main kernel/huawei/kirin970
   ```

3. Extract all the blobs (vendor/odm, camera, stock camera app) from your own firmware — neither repo ships blobs:

   ```bash
   ./vendor/huawei/emily/extract-files.sh /path/to/update_full_base.zip
   ```

   Use the EMUI 9.1.0.312 EML-AL00 `update_full_base.zip` (the firmware package belongs to Huawei
   and is not shipped here or in the releases — get it from official channels yourself). The script
   pulls VENDOR / ODM / PRODUCT / SYSTEM out of `UPDATE.APP`, converts them to raw with
   `sparse2raw.py`, dumps the vendor / odm blobs with `debugfs` into `vendor/huawei/emily/proprietary/`,
   copies the `/etc/vintf` manifests into `vendor/huawei/emily/vintf/`, and extracts the stock camera
   app + EMUI camera libs + `hwpostcamera.jar` into `vendor/huawei/emily/system/`.
4. Build:

   ```bash
   lunch aosp_emily-userdebug
   m bacon
   ```

   Output lands in `out/target/product/emily/`.

## Device tree notes

- Product name is `aosp_emily`; `AndroidProducts.mk` exposes user / userdebug / eng lunch choices
- Kernel is pinned to 4.9: `TARGET_PREBUILT_KERNEL := device/huawei/emily/prebuilts/Image.gz`
  (the 4.9.148 root kernel from `BakaSU-for-Kirin-970`)
- Partitions follow EMUI 9.1.0.312 (EML-AL00): A-only with dynamic partitions (super holds
  odm / product / system / system_ext / vendor), metadata on system
- Recovery is PixelExperience's AOSP recovery (`TARGET_USES_AOSP_RECOVERY := true`), built as `recovery.img`
- BakaSU 4.2.0-rc3 is preinstalled as the root manager (APK from Baka-SU/BakaSU, GPL-3.0,
  license in `prebuilts/BakaSU/`). Heads up: built-in root can break banking / payment /
  integrity-checking apps.
- VINTF compatibility check is skipped when packaging the OTA: the EMUI 9 vendor HALs are
  too old for FCM level 5, but Android 13's init does not run this check at boot, so the
  device still boots fine.
- Performance and power tuning in `vendor.prop` and `init.kirin970.rc`; works on both 4G
  and 6G RAM variants.

## Known issues

- Signed with testkeys
- No face unlock (not supported by the vendor)
- VINTF / CTS do not pass
- Not fully tested; feel free to report issues

## Credits

- Pixel Experience, AOSP, LineageOS — ROM base, device tree templates and compat layer
- Baka-SU/BakaSU, tiann/KernelSU — root solution
- simonpunk/susfs4ksu — SUSFS patches
- Surdu Petru and LineageOS — Huawei P20 Pro (charlotte) device tree used as reference
- Huawei EMUI 9.1 firmware — source of the vendor / odm blobs (copyright Huawei)
- DeepSeek — assisted with the build

## License

Code keeps the upstream licenses; device tree files are Apache-2.0 (see `LICENSE`).
Blobs extracted from the EMUI firmware remain the property of Huawei and are not part of
this repository.

## Copyright and distribution notes

- This repository contains **only device tree configuration, build scripts, patches and
  documentation**. It ships no Huawei proprietary blobs, no EMUI firmware, no commercial apps or
  media assets, and no ROM/image is distributed in Releases.
- The vendor tree (https://github.com/wdsjisverygood/vendor_huawei_emily) follows the usual
  custom-ROM layout but ships **no blobs at all**: only makefiles, extraction scripts and
  `proprietary-files.txt`. `extract-files.sh` extracts the full blob set (vendor/odm, camera
  files, stock camera app, camera libs) locally from a firmware package you own; it only reads
  local files and never downloads anything. Those extracted blobs come from EMUI 9.1.0.312 and
  remain Huawei copyright — personal compatibility testing only, no commercial use, do not
  redistribute them.
- Camera: the default build keeps only the AOSP standard camera declarations
  (`android.hardware.camera.provider` and the camera feature permission XMLs). Huawei camera
  blobs, the EMUI camera libs and the stock `HwCamera2` app are not in the public repositories;
  `vendor/huawei/emily/extract-files.sh` extracts them locally from your own firmware. For the
  Huawei camera HAL wiring apply `patches/camera_hal_emui9.patch` and build with
  `EMILY_INCLUDE_CAMERA=true`.
- Kernel: upstream kernel source is GPL-2.0 (Huawei open source), BakaSU is GPL-3.0, SUSFS keeps
  its original license; the modified kernel source is published at
  https://github.com/wdsjisverygood/BakaSU-for-Kirin-970 .
- This is an unofficial personal port, not affiliated with Huawei, Google, Pixel Experience or
  LineageOS. Non-commercial use only; do not present it as official.
- Upstream device trees referenced: Trijal08, LineageOS kirin970-common, Surdu Petru (charlotte),
  SuspectWorkers (hi3660/compat). Their copyright headers and licenses are kept.
- You need your own device and legitimate firmware; flashing is at your own risk.
