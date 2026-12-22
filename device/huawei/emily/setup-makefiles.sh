#!/bin/bash
#
# SPDX-License-Identifier: Apache-2.0
#
# The vendor makefiles are static (checked in to the vendor tree), so nothing has
# to be regenerated here. This wrapper checks the vendor tree and the extracted
# blobs, and tells you what to run if something is missing.
#
# Usage: ./setup-makefiles.sh
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
VENDOR_DIR="$SRC_ROOT/vendor/huawei/emily"

if [ ! -x "$VENDOR_DIR/setup-makefiles.sh" ]; then
    echo "vendor tree not found: $VENDOR_DIR" >&2
    echo "Clone https://github.com/wdsjisverygood/vendor_huawei_emily.git to vendor/huawei/emily first." >&2
    exit 1
fi

exec "$VENDOR_DIR/setup-makefiles.sh" "$@"
