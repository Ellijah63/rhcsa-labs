#!/usr/bin/env bash
set -euo pipefail

echo "[setup] 1/2: Configuring NFS home directory exports on servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q nfs-utils &>/dev/null || dnf install -y nfs-utils

rm -rf /srv/netusers
mkdir -p /srv/netusers/netuser10 /srv/netusers/netuser11

echo "NETUSER10-HOME-OK" > /srv/netusers/netuser10/.profile-marker
echo "NETUSER11-HOME-OK" > /srv/netusers/netuser11/.profile-marker
chmod -R 755 /srv/netusers
chmod 644 /srv/netusers/netuser10/.profile-marker /srv/netusers/netuser11/.profile-marker

# Replace any prior lab export entry cleanly
sed -i '/\/srv\/netusers/d' /etc/exports
echo "/srv/netusers 192.168.56.0/24(rw,sync,no_subtree_check)" >> /etc/exports

systemctl enable --now nfs-server
exportfs -rav &>/dev/null

firewall-cmd --permanent --add-service=nfs &>/dev/null || true
firewall-cmd --permanent --add-service=mountd &>/dev/null || true
firewall-cmd --permanent --add-service=rpc-bind &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[setup] 2/2: Preparing serverb for autofs-home-sim..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

systemctl disable --now autofs 2>/dev/null || true
rm -f /etc/auto.master.d/netusers.autofs /etc/auto.netusers
sed -i '/\/netusers/d' /etc/auto.master 2>/dev/null || true
umount -lf /netusers/* 2>/dev/null || true
rm -rf /netusers

echo "[setup] Ready. Run: rhcsa-lab task autofs-home-sim"
REMOTE
