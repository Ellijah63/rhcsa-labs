#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning swap-part-sim artifacts from serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

UUID=$(blkid -o value -s UUID /dev/loop0p1 2>/dev/null || true)
swapoff /dev/loop0p1 2>/dev/null || true
sed -i '/loop0p1/d' /etc/fstab
if [ -n "$UUID" ]; then
    sed -i "/$UUID/d" /etc/fstab
fi

systemctl stop rhcsa-swap-loop.service 2>/dev/null || true
systemctl disable rhcsa-swap-loop.service 2>/dev/null || true
losetup -d /dev/loop0 2>/dev/null || true
rm -f /var/lib/rhcsa-swap-disk.img /etc/systemd/system/rhcsa-swap-loop.service /root/.orig_swap.bak
systemctl daemon-reload

echo "[reset] Clean."
REMOTE
