#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Restoring repos on serverb and cleaning ftp-exam-sim..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

systemctl disable --now vsftpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=ftp 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true
rm -rf /var/ftp/pub/releases

# Remove lab repo files and restore original .repo files
rm -f /etc/yum.repos.d/*.repo
if [ -d /etc/yum.repos.d/disabled-bak ]; then
    mv /etc/yum.repos.d/disabled-bak/*.repo /etc/yum.repos.d/ 2>/dev/null || true
    rmdir /etc/yum.repos.d/disabled-bak 2>/dev/null || true
fi
dnf clean all &>/dev/null || true
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rm -rf /var/www/html/repo
systemctl disable --now httpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=http &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[reset] Clean."
