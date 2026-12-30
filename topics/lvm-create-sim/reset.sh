#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning lvm-create-sim artifacts from serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
umount -lf /mnt/data 2>/dev/null || true
sed -i '/\/mnt\/data/d' /etc/fstab 2>/dev/null || true
lvremove -fy /dev/vg_data/lv_app 2>/dev/null || true
vgremove -fy vg_data 2>/dev/null || true
for dev in $(losetup -j /var/tmp/lvm-create-disk.img 2>/dev/null | cut -d: -f1); do
    pvremove -fy "$dev" 2>/dev/null || true
    losetup -d "$dev" 2>/dev/null || true
done
rm -f /var/tmp/lvm-create-disk.img /var/tmp/lvm-create.loop
rmdir /mnt/data 2>/dev/null || true
systemctl daemon-reload 2>/dev/null || true
REMOTE

echo "[reset] Clean."
