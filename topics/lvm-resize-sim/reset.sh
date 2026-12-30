#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning lvm-resize-sim loopback volume from serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
umount -lf /mnt/data 2>/dev/null || true
lvremove -fy /dev/vg_storage/lv_data 2>/dev/null || true
vgremove -fy vg_storage 2>/dev/null || true
for dev in $(losetup -j /var/tmp/lvm-resize-disk.img 2>/dev/null | cut -d: -f1); do
    pvremove -fy "$dev" 2>/dev/null || true
    losetup -d "$dev" 2>/dev/null || true
done
rm -f /var/tmp/lvm-resize-disk.img
rmdir /mnt/data 2>/dev/null || true
REMOTE

echo "[reset] Clean."
