# 华为 P20 (emily) · Pixel Experience 13 非官方移植

[English](README.md)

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
wallpaper/              编译时用的默认壁纸
```

vendor 树（makefile、`Android.bp`、提取脚本、`overrides/` 和 `proprietary-files.txt`）放在单独的仓库，
需要放到源码树的 `vendor/huawei/emily/`：https://github.com/wdsjisverygood/vendor_huawei_emily ，
里面只有 makefile、提取脚本和 `proprietary-files.txt`，不含任何 blob。

`patches/` 里是 6 个补丁，改的是 PE13 源码树里不在设备树范围内的文件：

- `0001` check_elf_file.py、`0002` fileslist_util.py：Python 3 兼容修复
- `0003` check_target_files_vintf.py：跳过 OTA 打包时的 VINTF 检查
- `0004` interface_utils.cpp：缺少的 HIDL 接口不直接判死
- `0005` property_contexts、`0006` vendor file_contexts：补上华为 vendor 属性的 SELinux 上下文

在源码树根目录执行 `patch -p1 < patches/000X-xxx.patch` 即可（或者 `git apply`）。

`patches/camera_hal_emui9.patch` 是可选补丁：给设备树加上华为相机 HAL 的接线（包列表、init rc、
ueventd、VINTF、vendor.prop）。公开仓库不带相机 blob、EMUI 相机系统库和原厂 `HwCamera2` App ——
用 vendor 仓库的 `extract-files.sh` 从你自己的 EMUI 9.1.0.312 固件本地提取，再打上这个补丁并用
`EMILY_INCLUDE_CAMERA=true` 编译即可。

## 编译

1. 同步 Pixel Experience 13 源码树。
2. 把本仓库放到源码树的 `device/huawei/emily/`，vendor 树放到 `vendor/huawei/emily/`，内核源码放到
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

   `./device/huawei/emily/extract-files.sh` 只是调用同一个脚本的壳；
   `./device/huawei/emily/setup-makefiles.sh` 用来检查是否提取完整。

   固件用 EMUI 9.1.0.312 国行 EML-AL00 的 `update_full_base.zip`（固件包版权归华为，仓库和发布页都不提供，请自己从官方渠道拿）。脚本从
   `UPDATE.APP` 里拿出 VENDOR / ODM / PRODUCT / SYSTEM 镜像，转成 raw 后用 `debugfs` 把 vendor / odm blob 导出到
   `vendor/huawei/emily/proprietary/`，把 `/etc/vintf` 清单导出到 `vendor/huawei/emily/vintf/`，还会把原厂相机 App、
   EMUI 相机库和 `hwpostcamera.jar` 提取到 `vendor/huawei/emily/system/`。提取出来的文件都在 `.gitignore` 里，**不要提交**。
4. 可选：替换默认壁纸（把 `wallpaper/default_wallpaper.png` 覆盖到
   `vendor/aosp/overlay/common/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png`
   和 `frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png`）。
5. 编译：

   ```bash
   lunch aosp_emily-userdebug
   m bacon
   ```

   产物在 `out/target/product/emily/`。

## 设备树说明

- 产品名 `aosp_emily`，`AndroidProducts.mk` 提供 user / userdebug / eng 三个 lunch 选项
- 内核固定 4.9：`BoardConfig.mk` 里 `TARGET_PREBUILT_KERNEL := device/huawei/emily/prebuilts/Image.gz`，
  就是 `BakaSU-for-Kirin-970` 仓库里那个 4.9.148 root 内核
- 分区严格按 EMUI 9.1.0.312（EML-AL00）的 GPT 来：A-only，没有 super 分区，也没有 B 槽；
  但华为把分区名都加了 `_a` 后缀（`system_a` / `vendor_a` / `product_a` / `odm_a` / `kernel_a` / `recovery_ramdisk_a`），
  所以 arm64-ab 的 GSI 反而能开机。没有独立的 system_ext 分区，system_ext 合在 system.img 里。
  `kernel_a` 放完整 boot 镜像（内核 + ramdisk），`recovery_ramdisk_a` 放只有 ramdisk 的 recovery（内核由 `kernel_a` 提供）。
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

## 版权与分发说明

- 本仓库**只包含设备树配置、构建脚本、补丁和文档**，不包含任何华为闭源 blob、EMUI 固件、
  商业 App、字体/铃声素材，也不在任何 Release 里分发 ROM 或镜像。
- vendor 树在 https://github.com/wdsjisverygood/vendor_huawei_emily ，按社区 vendor 树习惯只放
  makefile、提取脚本和 `proprietary-files.txt`，**不含任何 blob**。`extract-files.sh` 可以从你自己
  拥有的固件本地提取全部 blob（vendor/odm、相机文件、原厂相机 App、相机系统库），只读本地文件、
  不下载任何东西。提取出的 blob 来自 EMUI 9.1.0.312，版权归华为，仅限个人兼容测试、禁止商用、请勿再分发。
- 相机：默认构建只保留 AOSP 标准相机接口声明（`android.hardware.camera.provider` 与 camera feature
  权限 XML）。华为相机 blob、EMUI 相机系统库和原厂 `HwCamera2` App 不在公开仓库里，用
  `vendor/huawei/emily/extract-files.sh` 从你自己的固件本地提取；要启用华为相机 HAL 请打上
  `patches/camera_hal_emui9.patch` 并用 `EMILY_INCLUDE_CAMERA=true` 编译。
- 内核：基础内核源码为 GPL-2.0（华为开源），BakaSU 为 GPL-3.0，SUSFS 补丁按其原许可证；
  对应的修改后内核源码在 https://github.com/wdsjisverygood/BakaSU-for-Kirin-970 。
- 本项目是非官方个人移植，与华为、Google、Pixel Experience、LineageOS 均无关联，禁止商用，
  不要用“官方”等字样宣传。
- 参考/引用了 Trijal08、LineageOS kirin970-common、Surdu Petru（charlotte）、SuspectWorkers（hi3660/compat）
  等上游设备树，保留其原文件头与许可证；致谢见上。
- 使用本项目需要你自己拥有对应设备与合法固件，刷机风险自负。

## 其他

（由于我还是个学生，而且我文笔和代码基础水平一般般，所以readme是deepseek帮写的，系统编译和适配也经过deepseek辅助，如果有问题反馈到issues，等有时间就修问题和发布修复版，请见谅(〒﹏〒)）

