# Huawei P20 (emily) · Unofficial Pixel Experience 13 port

[中文](README_CN.md)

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
wallpaper/              default wallpaper used in the build
```

The vendor tree (makefiles, `Android.bp`, extraction scripts, `overrides/` and
`proprietary-files.txt`) lives in its own repository and goes to `vendor/huawei/emily/`:
https://github.com/wdsjisverygood/vendor_huawei_emily — it holds only makefiles, extraction scripts and a blob path list, no blobs.

`patches/` holds six patches for files in the PE13 tree outside the device tree:

- `0001` check_elf_file.py, `0002` fileslist_util.py — Python 3 fixes
- `0003` check_target_files_vintf.py — skip the VINTF check when packaging the OTA
- `0004` interface_utils.cpp — do not fail hard on missing HIDL interfaces
- `0005` property_contexts, `0006` vendor file_contexts — SELinux contexts for Huawei vendor properties

Apply them from the source tree root with `patch -p1 < patches/000X-xxx.patch` (or `git apply`).

`patches/camera_hal_emui9.patch` is optional: it adds the Huawei camera HAL wiring to the device
tree (packages, init rc, ueventd, VINTF, vendor.prop). The public repositories do not ship the
camera blobs, the EMUI camera libs or the stock `HwCamera2` app — run the vendor tree's
`extract-files.sh` with your own EMUI 9.1.0.312 firmware to get them locally, then apply the
patch and build with `EMILY_INCLUDE_CAMERA=true`.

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

   `./device/huawei/emily/extract-files.sh` is a wrapper that calls the same script, and
   `./device/huawei/emily/setup-makefiles.sh` checks that everything was extracted.

   Use the EMUI 9.1.0.312 EML-AL00 `update_full_base.zip` (the firmware package belongs to Huawei
   and is not shipped here or in the releases — get it from official channels yourself). The script
   pulls VENDOR / ODM / PRODUCT / SYSTEM out of `UPDATE.APP`, converts them to raw with
   `sparse2raw.py`, dumps the vendor / odm blobs with `debugfs` into `vendor/huawei/emily/proprietary/`,
   copies the `/etc/vintf` manifests into `vendor/huawei/emily/vintf/`, and extracts the stock camera
   app + EMUI camera libs + `hwpostcamera.jar` into `vendor/huawei/emily/system/`. All of it is
   gitignored — never commit the extracted files.
4. Optional: replace the default wallpaper (copy `wallpaper/default_wallpaper.png` over
   `vendor/aosp/overlay/common/frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png`
   and `frameworks/base/core/res/res/drawable-nodpi/default_wallpaper.png`).
5. Build:

   ```bash
   lunch aosp_emily-userdebug
   m bacon
   ```

   Output lands in `out/target/product/emily/`.

## Device tree notes

- Product name is `aosp_emily`; `AndroidProducts.mk` exposes user / userdebug / eng lunch choices
- Kernel is pinned to 4.9: `TARGET_PREBUILT_KERNEL := device/huawei/emily/prebuilts/Image.gz`
  (the 4.9.148 root kernel from `BakaSU-for-Kirin-970`)
- Partitions follow the EMUI 9.1.0.312 (EML-AL00) GPT exactly: A-only, no super partition and
  no B slot, but Huawei puts an `_a` suffix on every partition name (`system_a` / `vendor_a` /
  `product_a` / `odm_a` / `kernel_a` / `recovery_ramdisk_a`) — which is why arm64-ab GSIs boot.
  There is no system_ext partition; system_ext is built into system.img. `kernel_a` holds the
  full boot image (kernel + ramdisk), `recovery_ramdisk_a` holds a ramdisk-only recovery (the
  kernel comes from `kernel_a`).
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
