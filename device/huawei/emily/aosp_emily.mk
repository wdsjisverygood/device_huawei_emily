#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/non_ab_device.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)

# Inherit from emily device (EMUI 9.1.0.312 base, 4.9 prebuilt kernel)
$(call inherit-product, $(LOCAL_PATH)/device.mk)

# Inherit some common PixelExperience stuff
$(call inherit-product, vendor/aosp/config/common_full_phone.mk)

PRODUCT_BRAND := HUAWEI
PRODUCT_DEVICE := emily
PRODUCT_MANUFACTURER := HUAWEI
PRODUCT_MODEL := P20
PRODUCT_NAME := aosp_emily

PRODUCT_GMS_CLIENTID_BASE := android-huawei
TARGET_BOOT_ANIMATION_RES := 1080
TARGET_GAPPS_ARCH := arm64
TARGET_USES_AOSP_RECOVERY := true
TARGET_FACE_UNLOCK_SUPPORTED := false

# Build props (EML-AL00 base)
# BUILD_FINGERPRINT 是 sysprop.mk 读取的 make 变量；PRODUCT_BUILD_PROP_OVERRIDES 会被拼进
# buildinfo.sh 的环境变量表（shell VAR=value 形式），只有 buildinfo.sh 认识的变量名才生效。
BUILD_FINGERPRINT := HUAWEI/EML-AL00/HWEML:10/HUAWEIEML-AL00/10.0.0.176C00:user/release-keys

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="EML-AL00-user 103.0.0 HUAWEIEML-AL00 165-CHN-LGRP1 release-keys" \
    BUILD_USERNAME=是小雫喵 \
    BUILD_DISPLAY_ID=TQ3A.230901.001.B1-tft246hd
