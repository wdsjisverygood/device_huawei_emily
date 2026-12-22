#!/bin/bash
#
# SPDX-License-Identifier: Apache-2.0
#
# Pull the EMUI 9.1.0.312 (EML-AL00) vendor / odm blobs into
# vendor/huawei/emily/proprietary and extract the VINTF manifests.
# The actual extraction script lives in the vendor tree:
# https://github.com/wdsjisverygood/vendor_huawei_emily
#
# Usage: ./extract-files.sh /path/to/update_full_base.zip
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
VENDOR_SCRIPT="$SRC_ROOT/vendor/huawei/emily/extract-files.sh"

if [ ! -x "$VENDOR_SCRIPT" ]; then
    echo "vendor tree not found: $VENDOR_SCRIPT" >&2
    echo "Clone https://github.com/wdsjisverygood/vendor_huawei_emily.git to vendor/huawei/emily first." >&2
    exit 1
fi

exec "$VENDOR_SCRIPT" "$@"
