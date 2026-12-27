#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
    local desc="$1"
    local cmd="$2"
    if ssh -o BatchMode=yes serverb "$cmd" &>/dev/null; then
        echo "  [PASS] [serverb] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] [serverb] $desc"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Verifying: Persistent 1.5 GiB Swap Partition on serverb ==="

check "Partition /dev/loop0p1 exists" \
    "[ -b /dev/loop0p1 ]"
check "Partition /dev/loop0p1 is approximately 1.5 GiB (1450-1650 MiB)" \
    "SIZE_MIB=\$(( \$(lsblk -b -dn -o SIZE /dev/loop0p1) / 1048576 )); [ \"\$SIZE_MIB\" -ge 1450 ] && [ \"\$SIZE_MIB\" -le 1650 ]"
check "/dev/loop0p1 is formatted as swap (blkid TYPE=swap)" \
    "blkid -o value -s TYPE /dev/loop0p1 | grep -qx 'swap'"
check "/dev/loop0p1 is currently active in swapon --show" \
    "swapon --show=NAME --noheadings | grep -qw '/dev/loop0p1'"
check "/etc/fstab has a persistent swap entry for /dev/loop0p1 (by path or UUID)" \
    "UUID=\$(blkid -o value -s UUID /dev/loop0p1); grep -vE '^[[:space:]]*#' /etc/fstab | grep -qE \"(/dev/loop0p1|UUID=\$UUID)[[:space:]]+(none|swap)[[:space:]]+swap\""
check "Original swap device(s) remain active and untouched" \
    "while read -r dev; do [ -n \"\$dev\" ] && swapon --noheadings --raw --output=NAME | grep -qx \"\$dev\" || exit 1; done < /root/.orig_swap.bak"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
