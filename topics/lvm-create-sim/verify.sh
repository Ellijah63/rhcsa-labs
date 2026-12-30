#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
    local desc="$1"
    local host="$2"
    local cmd="$3"
    if ssh -o BatchMode=yes "$host" "$cmd" &>/dev/null; then
        echo "  [PASS] [$host] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] [$host] $desc"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Verifying: Create VG (16M PE) & Extent-Based LV on serverb ==="

check "Volume group vg_data exists" serverb \
    "vgs vg_data"
check "vg_data PE size is exactly 16.00 MiB" serverb \
    "PE=\$(vgs --noheadings --units m --nosuffix -o vg_extent_size vg_data | tr -d ' '); [ \"\$PE\" = '16.00' ]"
check "Logical volume vg_data/lv_app exists" serverb \
    "lvs vg_data/lv_app"
check "lv_app has exactly 50 logical extents (800 MiB)" serverb \
    "EXT=\$(lvs --noheadings -o lv_le_count vg_data/lv_app | tr -d ' '); [ \"\$EXT\" = '50' ]"
check "lv_app is formatted as ext4" serverb \
    "blkid -o value -s TYPE /dev/vg_data/lv_app | grep -qx 'ext4'"
check "/mnt/data is currently mounted from lv_app" serverb \
    "findmnt -M /mnt/data -o SOURCE --noheadings | grep -qE 'vg_data-lv_app|vg_data/lv_app'"
check "/etc/fstab contains persistent ext4 mount entry for /mnt/data" serverb \
    "grep -qE '^[^#].*[[:space:]]+/mnt/data[[:space:]]+ext4' /etc/fstab"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
