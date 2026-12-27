#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning vsftpd-anon-sim artifacts from serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

systemctl disable --now vsftpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=ftp 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true
rm -rf /var/ftp/pub/releases

echo "[reset] Clean."
REMOTE
