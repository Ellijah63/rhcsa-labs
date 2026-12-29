#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning autofs-home-sim artifacts from servera and serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
systemctl disable --now autofs 2>/dev/null || true
rm -f /etc/auto.master.d/netusers.autofs /etc/auto.netusers
sed -i '/\/netusers/d' /etc/auto.master 2>/dev/null || true
umount -lf /netusers/* 2>/dev/null || true
rm -rf /netusers
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
sed -i '/\/srv\/netusers/d' /etc/exports
exportfs -rav &>/dev/null || true
rm -rf /srv/netusers
systemctl disable --now nfs-server 2>/dev/null || true
firewall-cmd --permanent --remove-service=nfs &>/dev/null || true
firewall-cmd --permanent --remove-service=mountd &>/dev/null || true
firewall-cmd --permanent --remove-service=rpc-bind &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[reset] Clean."
