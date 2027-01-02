#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning ext4-part-sim artifacts from serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
umount -lf /mnt/data 2>/dev/null || true
sed -i '/\/mnt\/data/d' /etc/fstab 2>/dev/null || true
for dev in $(losetup -j /var/tmp/ext4-part-disk.img 2>/dev/null | cut -d: -f1); do
    losetup -d "$dev" 2>/dev/null || true
done
rm -f /var/tmp/ext4-part-disk.img /var/tmp/ext4-part.loop
rmdir /mnt/data 2>/dev/null || true
systemctl daemon-reload 2>/dev/null || true
REMOTE

echo "[reset] Clean."
