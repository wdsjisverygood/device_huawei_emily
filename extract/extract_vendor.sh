#!/usr/bin/env bash
#
# 从 EMUI 9.1.0.312 (EML-AL00) 官方固件提取 vendor/odm blobs 和 VINTF 清单。
# 本仓库不包含任何华为闭源文件，编译前需要自己跑一遍这个脚本。
#
# 用法:
#   ./extract/extract_vendor.sh /path/to/update_full_base.zip
#   ./extract/extract_vendor.sh /path/to/update_full_base_dir   # 目录里有 UPDATE.APP
#
# 依赖: python3、unzip（可选）、debugfs（e2fsprogs）
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
WORK="${WORK:-$ROOT/.extract_work}"

SRC="${1:-}"
if [ -z "$SRC" ]; then
    echo "usage: $0 <update_full_base.zip | dir containing UPDATE.APP>" >&2
    exit 1
fi

mkdir -p "$WORK"

if [ -d "$SRC" ]; then
    APP="$SRC/UPDATE.APP"
elif [[ "$SRC" == *.zip ]]; then
    echo "[*] unzipping UPDATE.APP from $SRC"
    unzip -o -q "$SRC" UPDATE.APP -d "$WORK" || unzip -o -q "$SRC" -d "$WORK"
    APP="$(find "$WORK" -maxdepth 2 -name UPDATE.APP | head -n 1)"
else
    APP="$SRC"
fi

if [ ! -f "$APP" ]; then
    echo "UPDATE.APP not found: $APP" >&2
    exit 1
fi

echo "[*] extracting VENDOR / ODM images from UPDATE.APP"
python3 "$HERE/extract_update_app.py" "$APP" "$WORK" VENDOR ODM

echo "[*] sparse -> raw"
python3 "$HERE/sparse2raw.py" "$WORK/VENDOR.img" "$WORK/VENDOR_raw.img"
python3 "$HERE/sparse2raw.py" "$WORK/ODM.img" "$WORK/ODM_raw.img"

VENDOR_OUT="$ROOT/vendor/huawei/emily/proprietary/vendor"
ODM_OUT="$ROOT/vendor/huawei/emily/proprietary/odm"

echo "[*] dumping vendor.img -> $VENDOR_OUT"
rm -rf "$VENDOR_OUT" "$ODM_OUT"
mkdir -p "$VENDOR_OUT" "$ODM_OUT"
debugfs -R "rdump / $VENDOR_OUT" "$WORK/VENDOR_raw.img" >/dev/null 2>&1 || true
echo "[*] dumping odm.img -> $ODM_OUT"
debugfs -R "rdump / $ODM_OUT" "$WORK/ODM_raw.img" >/dev/null 2>&1 || true
# rdump 会在目标目录里建 lost+found，清掉
rm -rf "$VENDOR_OUT/lost+found" "$ODM_OUT/lost+found"

echo "[*] extracting VINTF manifests"
VINTF_V="$ROOT/vendor/huawei/emily/vintf/vendor"
VINTF_O="$ROOT/vendor/huawei/emily/vintf/odm"
mkdir -p "$VINTF_V" "$VINTF_O"
debugfs -R "dump /etc/vintf/manifest.xml $VINTF_V/manifest.xml" "$WORK/VENDOR_raw.img" >/dev/null 2>&1 || true
debugfs -R "dump /etc/vintf/compatibility_matrix.xml $VINTF_V/compatibility_matrix.xml" "$WORK/VENDOR_raw.img" >/dev/null 2>&1 || true
debugfs -R "dump /etc/vintf/manifest.xml $VINTF_O/manifest.xml" "$WORK/ODM_raw.img" >/dev/null 2>&1 || true

echo "[*] applying vendor rc overrides"
OVR="$ROOT/vendor/huawei/emily/overrides"
if [ -d "$OVR" ]; then
    for p in "$OVR"/*.patch; do
        [ -e "$p" ] || continue
        if patch -p1 -d "$ROOT/vendor/huawei/emily/proprietary" --forward --batch < "$p" >/dev/null 2>&1; then
            echo "    applied $(basename "$p")"
        else
            echo "    FAILED $(basename "$p")" >&2
        fi
    done
fi

echo "[*] done"
echo "    vendor files: $(find "$VENDOR_OUT" -type f | wc -l)"
echo "    odm files:    $(find "$ODM_OUT" -type f | wc -l)"
