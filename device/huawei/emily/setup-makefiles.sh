#!/bin/bash
#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# The vendor makefiles in this tree are static (no generated blobs list),
# so there is nothing to regenerate here. Blobs are extracted with
# extract-files.sh from the vendor tree (vendor_huawei_emily).
#

set -e

echo "Nothing to do: vendor/huawei/emily makefiles are static."
echo "Run ./extract-files.sh <update_full_base.zip> to extract the blobs."
