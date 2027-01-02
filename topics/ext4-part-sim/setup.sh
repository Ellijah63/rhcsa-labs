#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing raw loopback disk on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q parted &>/dev/null || dnf install -y parted
rpm -q e2fsprogs &>/dev/null || dnf install -y e2fsprogs

# Clean up any previous run
umount -lf /mnt/data 2>/dev/null || true
sed -i '/\/mnt\/data/d' /etc/fstab 2>/dev/null || true
for dev in $(losetup -j /var/tmp/ext4-part-disk.img 2>/dev/null | cut -d: -f1); do
    losetup -d "$dev" 2>/dev/null || true
done
rm -f /var/tmp/ext4-part-disk.img /var/tmp/ext4-part.loop

# Create a 1 GiB raw loopback disk with partition scanning enabled (-P)
truncate -s 1G /var/tmp/ext4-part-disk.img
LOOP_DEV=$(losetup -f -P --show /var/tmp/ext4-part-disk.img)
echo "$LOOP_DEV" > /var/tmp/ext4-part.loop

systemctl daemon-reload 2>/dev/null || true

echo "[setup] Ready. Raw loopback device staged at: $LOOP_DEV"
echo "[setup] Run: rhcsa-lab task ext4-part-sim"
REMOTE
