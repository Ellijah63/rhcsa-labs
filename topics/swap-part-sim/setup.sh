#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Staging 4 GiB scratch disk (/dev/loop0) on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

# Ensure parted/util-linux tools are present
rpm -q parted &>/dev/null || dnf install -y parted

# Clean any prior swap-part-sim setup
swapoff /dev/loop0p1 2>/dev/null || true
sed -i '/loop0p1/d' /etc/fstab
systemctl stop rhcsa-swap-loop.service 2>/dev/null || true
systemctl disable rhcsa-swap-loop.service 2>/dev/null || true
losetup -d /dev/loop0 2>/dev/null || true
rm -f /var/lib/rhcsa-swap-disk.img /etc/systemd/system/rhcsa-swap-loop.service

# Create a 4 GiB sparse image and attach it as /dev/loop0 with partition scan (-P)
truncate -s 4G /var/lib/rhcsa-swap-disk.img
losetup -P /dev/loop0 /var/lib/rhcsa-swap-disk.img

# Persist /dev/loop0 across reboots
cat <<'UNIT' > /etc/systemd/system/rhcsa-swap-loop.service
[Unit]
Description=RHCSA Lab Loopback Disk (/dev/loop0)
DefaultDependencies=no
After=local-fs.target
Before=swap.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/sbin/losetup -P /dev/loop0 /var/lib/rhcsa-swap-disk.img
ExecStop=/usr/sbin/losetup -d /dev/loop0

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable rhcsa-swap-loop.service

# Snapshot the original swap device count/names for verify.sh
swapon --noheadings --raw --output=NAME | sort > /root/.orig_swap.bak

echo "[setup] /dev/loop0 (4 GiB) is ready on serverb. Run: rhcsa-lab task swap-part-sim"
REMOTE
