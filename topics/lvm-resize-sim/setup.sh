#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing loopback LVM volume on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q lvm2 &>/dev/null || dnf install -y lvm2
rpm -q e2fsprogs &>/dev/null || dnf install -y e2fsprogs

# Tear down any previous run cleanly
umount -lf /mnt/data 2>/dev/null || true
lvremove -fy /dev/vg_storage/lv_data 2>/dev/null || true
vgremove -fy vg_storage 2>/dev/null || true
for dev in $(losetup -j /var/tmp/lvm-resize-disk.img 2>/dev/null | cut -d: -f1); do
    pvremove -fy "$dev" 2>/dev/null || true
    losetup -d "$dev" 2>/dev/null || true
done
rm -f /var/tmp/lvm-resize-disk.img

# Create a 1 GiB loopback disk and build the 190 MiB LV
truncate -s 1G /var/tmp/lvm-resize-disk.img
LOOP_DEV=$(losetup -f --show /var/tmp/lvm-resize-disk.img)

pvcreate -ff -y "$LOOP_DEV" >/dev/null
vgcreate vg_storage "$LOOP_DEV" >/dev/null
lvcreate -y -L 190M -n lv_data vg_storage >/dev/null

mkfs.ext4 -F /dev/vg_storage/lv_data >/dev/null 2>&1
mkdir -p /mnt/data
mount /dev/vg_storage/lv_data /mnt/data

echo "LVM-DATA-INTACT-2027" > /mnt/data/app-state.txt
sync

echo "[setup] Ready. Current LV size:"
lvs vg_storage/lv_data --noheadings -o lv_name,lv_size
echo "[setup] Run: rhcsa-lab task lvm-resize-sim"
REMOTE
