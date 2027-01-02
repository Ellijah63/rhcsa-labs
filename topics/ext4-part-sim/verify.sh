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

echo "=== Verifying: 512M ext4 Partition & Persistent Mount on serverb ==="

check "Partition <loop>p1 exists on staged loopback device" serverb \
    "DEV=\$(cat /var/tmp/ext4-part.loop); [ -b \"\${DEV}p1\" ]"
check "Partition size is between 490 MiB and 540 MiB" serverb \
    "DEV=\$(cat /var/tmp/ext4-part.loop); SIZE_B=\$(lsblk -bno SIZE \"\${DEV}p1\" | tr -d ' '); [ \"\$SIZE_B\" -ge 513802240 ] && [ \"\$SIZE_B\" -le 566231040 ]"
check "Partition is formatted as ext4" serverb \
    "DEV=\$(cat /var/tmp/ext4-part.loop); blkid -o value -s TYPE \"\${DEV}p1\" | grep -qx 'ext4'"
check "/mnt/data is currently mounted from <loop>p1" serverb \
    "DEV=\$(cat /var/tmp/ext4-part.loop); findmnt -M /mnt/data -o SOURCE --noheadings | grep -qx \"\${DEV}p1\""
check "/etc/fstab contains persistent ext4 mount entry for /mnt/data" serverb \
    "grep -qE '^[^#].*[[:space:]]+/mnt/data[[:space:]]+ext4' /etc/fstab"
check "mount -a completes without error" serverb \
    "mount -a"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
