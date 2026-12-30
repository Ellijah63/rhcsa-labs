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

echo "=== Verifying: Extend Mounted Logical Volume on serverb ==="

check "Logical volume vg_storage/lv_data exists" serverb \
    "lvs vg_storage/lv_data"
check "LV size is between 280 MiB and 320 MiB" serverb \
    "SIZE_B=\$(lvs --noheadings --units b --nosuffix -o lv_size vg_storage/lv_data | tr -d ' '); [ \"\$SIZE_B\" -ge 293601280 ] && [ \"\$SIZE_B\" -le 335544320 ]"
check "/mnt/data is currently mounted" serverb \
    "findmnt -M /mnt/data"
check "Mounted ext4 filesystem size is between 250 MiB and 330 MiB" serverb \
    "FS_KB=\$(df -k --output=size /mnt/data | tail -n1 | tr -d ' '); [ \"\$FS_KB\" -ge 256000 ] && [ \"\$FS_KB\" -le 337920 ]"
check "Existing data in /mnt/data/app-state.txt is intact" serverb \
    "grep -qx 'LVM-DATA-INTACT-2027' /mnt/data/app-state.txt"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
