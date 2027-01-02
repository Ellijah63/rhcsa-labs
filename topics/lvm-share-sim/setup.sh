#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing raw loopback disk on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q lvm2 &>/dev/null || dnf install -y lvm2
rpm -q e2fsprogs &>/dev/null || dnf install -y e2fsprogs

# Clean up any prior run
umount -lf /mnt/data 2>/dev/null || true
sed -i '/\/mnt\/data/d' /etc/fstab 2>/dev/null || true
lvremove -fy /dev/vgshare/lvshare 2>/dev/null || true
vgremove -fy vgshare 2>/dev/null || true
for dev in $(losetup -j /var/tmp/lvm-share-disk.img 2>/dev/null | cut -d: -f1); do
    pvremove -fy "$dev" 2>/dev/null || true
    losetup -d "$dev" 2>/dev/null || true
done
rm -f /var/tmp/lvm-share-disk.img /var/tmp/lvm-share.loop

# Create a 1 GiB raw loopback disk
truncate -s 1G /var/tmp/lvm-share-disk.img
LOOP_DEV=$(losetup -f --show /var/tmp/lvm-share-disk.img)
echo "$LOOP_DEV" > /var/tmp/lvm-share.loop

systemctl daemon-reload 2>/dev/null || true

echo "[setup] Ready. Raw loopback device staged at: $LOOP_DEV"
echo "[setup] Run: rhcsa-lab task lvm-share-sim"
REMOTE
