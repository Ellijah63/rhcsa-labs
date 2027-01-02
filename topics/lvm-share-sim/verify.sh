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

echo "=== Verifying: Create VG (8M PE) & LV (lvshare, 50 extents) on serverb ==="

check "Volume group vgshare exists with 8.00 MiB PE size" serverb \
    "PE=\$(vgs --noheadings --units m --nosuffix -o vg_extent_size vgshare | tr -d ' '); [ \"\$PE\" = '8.00' ]"
check "Logical volume vgshare/lvshare exists" serverb \
    "lvs vgshare/lvshare"
check "lvshare has exactly 50 logical extents" serverb \
    "EXT=\$(lvs --noheadings -o seg_size_pe vgshare/lvshare | tr -d ' '); [ \"\$EXT\" = '50' ]"
check "lvshare size is between 380 MiB and 400 MiB" serverb \
    "SIZE_B=\$(lvs --noheadings --units b --nosuffix -o lv_size vgshare/lvshare | tr -d ' '); [ \"\$SIZE_B\" -ge 398458880 ] && [ \"\$SIZE_B\" -le 419430400 ]"
check "lvshare is formatted as ext4" serverb \
    "blkid -o value -s TYPE /dev/vgshare/lvshare | grep -qx 'ext4'"
check "/mnt/data is currently mounted from lvshare" serverb \
    "findmnt -M /mnt/data -o SOURCE --noheadings | grep -qE 'vgshare-lvshare|vgshare/lvshare'"
check "/etc/fstab contains persistent ext4 mount entry for /mnt/data" serverb \
    "grep -qE '^[^#].*[[:space:]]+/mnt/data[[:space:]]+ext4' /etc/fstab"
check "mount -a completes without error" serverb \
    "mount -a"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
