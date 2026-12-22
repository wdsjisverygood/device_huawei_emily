#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Device: Huawei P20 China (EML-AL00, emily, Kirin 970)
# Base firmware: EMUI 9.1.0.312 (vendor / odm / system)
# Kernel: prebuilt Linux 4.9 (BakaSU + SUSFS v2.3.0)

DEVICE_PATH := device/huawei/emily
COMPAT_PATH := device/huawei/compat

# Allow missing dependencies (legacy EMUI 9 vendor tree)
ALLOW_MISSING_DEPENDENCIES := true

# APEX
OVERRIDE_TARGET_FLATTEN_APEX := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a73

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a73

TARGET_IS_64_BIT := true

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := kirin970
TARGET_NO_BOOTLOADER := true

# Build flags
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_USES_BUILD_COPY_HEADERS := true
BUILD_BROKEN_DUP_RULES := true

# Display
TARGET_SCREEN_DENSITY := 480

# Init
$(call soong_config_set,libinit,vendor_init_lib, //$(DEVICE_PATH)/resources:init_hisi)
TARGET_RECOVERY_DEVICE_MODULES := init_hisi

# Kernel: prebuilt 4.9 root kernel (BakaSU + SUSFS v2.3.0, EMUI 9 base)
# Source: https://github.com/wdsjisverygood/BakaSU-for-Kirin-970
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilts/Image.gz
BOARD_KERNEL_IMAGE_NAME := Image.gz
# Kernel source / UAPI headers for soong's generated_kernel_headers.
# Clone https://github.com/wdsjisverygood/BakaSU-for-Kirin-970 to kernel/huawei/kirin970
# (a minimal UAPI headers tree works too if you only use the prebuilt kernel image).
TARGET_KERNEL_SOURCE := kernel/huawei/kirin970
TARGET_KERNEL_HEADERS := kernel/huawei/kirin970

# Huawei EMUI 9 layout: kernel_a holds the full boot image (kernel + ramdisk),
# recovery_ramdisk_a holds a ramdisk-only recovery image (kernel is loaded from kernel_a).
BOARD_CUSTOM_BOOTIMG := true
BOARD_CUSTOM_BOOTIMG_HAS_RAMDISK := false
BOARD_CUSTOM_BOOTIMG_MK := $(COMPAT_PATH)/mkbootimg.mk

BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_BASE := 0x00078000
BOARD_KERNEL_OFFSET := 0x00008000
# mkbootimg computes addr = base + offset. EMUI 9.1.0.312 KERNEL.img header:
# kernel 0x80000 / ramdisk 0x7c00000 / second 0xf00000 / tags 0x7a00000
BOARD_KERNEL_TAGS_OFFSET := 0x07998000
BOARD_RAMDISK_OFFSET := 0x07b88000
BOARD_SECOND_OFFSET := 0x00e88000
BOARD_BOOT_HEADER_VERSION := 1
BOARD_KERNEL_CMDLINE := loglevel=4 initcall_debug=n page_tracker=on unmovable_isolate1=2:192M,3:224M,4:256M printktimer=0xfff0a000,0x534,0x538
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive
BOARD_KERNEL_CMDLINE += androidboot.init_fatal_reboot_target=recovery
BOARD_MKBOOTIMG_ARGS := --kernel_offset $(BOARD_KERNEL_OFFSET) --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --second_offset $(BOARD_SECOND_OFFSET) --tags_offset $(BOARD_KERNEL_TAGS_OFFSET) --header_version $(BOARD_BOOT_HEADER_VERSION)

# A/B
AB_OTA_UPDATER := false

# Partitions (Huawei EMUI 9.1.0.312 GPT for EML-AL00, emily)
# Huawei uses _a suffixes on partition names even though the device is A-only and
# has no super partition. Sizes below match the stock GPT (ptable.img).
BOARD_BOOTIMAGE_PARTITION_SIZE := 25165824        # kernel_a (24 MB)
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432    # recovery_ramdisk_a (32 MB)
BOARD_RECVENDORIMAGE_PARTITION_SIZE := 16777216   # recovery_vendor_a (16 MB)
BOARD_CACHEIMAGE_PARTITION_SIZE := 134217728      # cache (128 MB)
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4362076160    # system_a (4160 MB)
BOARD_VENDORIMAGE_PARTITION_SIZE := 998244352     # vendor_a (952 MB)
BOARD_PRODUCTIMAGE_PARTITION_SIZE := 620756992    # product_a (592 MB)
BOARD_ODMIMAGE_PARTITION_SIZE := 150994944        # odm_a (144 MB)

BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
# There is no system_ext partition on emily. TARGET_COPY_OUT_SYSTEM_EXT is left
# at its default (system/system_ext), so system_ext files go into system.img.

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_FLASH_BLOCK_SIZE := 131072

TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := product

# Platform
TARGET_BOARD_PLATFORM := kirin970

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Recovery (PixelExperience AOSP recovery)
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/fstab.kirin970
TARGET_RECOVERY_PIXEL_FORMAT := BGRA_8888
BOARD_USES_FULL_RECOVERY_IMAGE := true

# Releasetools
TARGET_RELEASETOOLS_EXTENSIONS := $(COMPAT_PATH)/releasetools

# Bluetooth
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(DEVICE_PATH)/resources/bluetooth
BOARD_HAVE_BLUETOOTH := true

# RIL
BOARD_PROVIDES_LIBRIL := true
ENABLE_VENDOR_RIL_SERVICE := true

# Root
BOARD_ROOT_EXTRA_FOLDERS += \
    3rdmodem \
    3rdmodemnvm \
    3rdmodemnvmbkp \
    modem_log \
    sec_storage \
    splash2

# Security patch level
VENDOR_SECURITY_PATCH := 2022-06-01

# SEPolicy
include device/huawei/compat/sepolicy/SEPolicy.mk

# VINTF
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/prebuilts/manifest.xml
DEVICE_MATRIX_FILE := $(DEVICE_PATH)/prebuilts/compatibility_matrix.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := \
    $(DEVICE_PATH)/prebuilts/framework_compatibility_matrix.xml \
    $(DEVICE_PATH)/device_framework_matrix.xml

# Graphics
TARGET_USES_VULKAN := true
TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS := 0x4000000

# Wifi (BCM4359, EMUI 9 firmware)
BOARD_WLAN_DEVICE := bcmdhd
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
CONFIG_DRIVER_NL80211 := y

WIFI_DRIVER_FW_PATH_AP := "/vendor/firmware/fw_bcm4359_apsta_hw.bin"
WIFI_DRIVER_FW_PATH_PARAM := "/sys/module/bcmdhd/parameters/firmware_path"
WIFI_DRIVER_FW_PATH_STA := "/vendor/firmware/fw_bcm4359_hw.bin"
WIFI_DRIVER_FW_PATH_P2P := "/vendor/firmware/fw_bcm4359_hw.bin"
WIFI_DRIVER_NVRAM_PATH_PARAM := "/sys/module/bcmdhd/parameters/nvram_path"
WIFI_DRIVER_NVRAM_PATH := "/vendor/firmware/nvram4359_hw_emily_v1.txt"

WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X
