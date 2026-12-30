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
lvremove -fy /dev/vg_data/lv_app 2>/dev/null || true
vgremove -fy vg_data 2>/dev/null || true
for dev in $(losetup -j /var/tmp/lvm-create-disk.img 2>/dev/null | cut -d: -f1); do
    pvremove -fy "$dev" 2>/dev/null || true
    losetup -d "$dev" 2>/dev/null || true
done
rm -f /var/tmp/lvm-create-disk.img /var/tmp/lvm-create.loop

# Create a 2 GiB raw loopback disk
truncate -s 2G /var/tmp/lvm-create-disk.img
LOOP_DEV=$(losetup -f --show /var/tmp/lvm-create-disk.img)
echo "$LOOP_DEV" > /var/tmp/lvm-create.loop

echo "[setup] Ready. Raw loopback device staged at: $LOOP_DEV"
echo "[setup] Run: rhcsa-lab task lvm-create-sim"
REMOTE
