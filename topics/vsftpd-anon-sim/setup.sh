#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing serverb for vsftpd-anon-sim..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

# Clean previous lab state
systemctl disable --now vsftpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=ftp 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true

# Stage the anonymous download directory and test file
mkdir -p /var/ftp/pub/releases
cat <<'DATA' > /var/ftp/pub/releases/build-info.txt
release=2027.1-rc1
channel=stable
node=serverb
DATA
chmod 755 /var/ftp /var/ftp/pub /var/ftp/pub/releases
chmod 644 /var/ftp/pub/releases/build-info.txt
restorecon -Rv /var/ftp &>/dev/null || true

echo "[setup] serverb is ready. Run: rhcsa-lab task vsftpd-anon-sim"
REMOTE
