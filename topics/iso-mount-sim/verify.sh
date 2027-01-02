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

echo "=== Verifying: Download boot.iso & Persistent Loop Mount on serverb ==="

check "/root/boot.iso exists and is non-empty" serverb \
    "[ -s /root/boot.iso ]"
check "/root/boot.iso is a valid ISO9660 image" serverb \
    "blkid -o value -s TYPE /root/boot.iso | grep -qx 'iso9660'"
check "/media/cdrom directory exists" serverb \
    "[ -d /media/cdrom ]"
check "/media/cdrom is currently mounted as iso9660" serverb \
    "findmnt -M /media/cdrom -o FSTYPE --noheadings | grep -qx 'iso9660'"
check "Mounted ISO contains readable README.txt marker" serverb \
    "grep -qx 'BOOT-ISO-VERIFIED-2027' /media/cdrom/README.txt"
check "/etc/fstab contains persistent loop iso9660 entry for /media/cdrom" serverb \
    "grep -qE '^/root/boot\.iso[[:space:]]+/media/cdrom[[:space:]]+iso9660[[:space:]]+.*loop' /etc/fstab"
check "mount -a succeeds with zero errors" serverb \
    "mount -a"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
