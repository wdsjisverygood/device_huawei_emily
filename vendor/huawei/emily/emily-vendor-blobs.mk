#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# EMUI 9.1.0.312 (EML) base blobs
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,vendor/huawei/emily/proprietary/odm/,odm/) \
    $(call find-copy-subdir-files,*,vendor/huawei/emily/proprietary/vendor/,vendor/)
