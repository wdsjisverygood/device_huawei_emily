#!/bin/bash
#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Pull the EMUI 9.1.0.312 (EML-AL00) vendor / odm blobs into
# vendor/huawei/emily/proprietary and extract the VINTF manifests.
#
# Usage: ./extract-files.sh /path/to/update_full_base.zip
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

exec "$REPO_ROOT/extract/extract_vendor.sh" "$@"
