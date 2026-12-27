#!/usr/bin/env bash
set -euo pipefail

echo "[setup] 1/2: Staging internal HTTP repo server on servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

# Ensure httpd, createrepo_c, and curl are available on servera
rpm -q httpd &>/dev/null || dnf install -y httpd
rpm -q createrepo_c &>/dev/null || dnf install -y createrepo_c
rpm -q curl &>/dev/null || dnf install -y curl

rm -rf /var/www/html/repo
mkdir -p /var/www/html/repo

# Download vsftpd RPM (and deps if any) into the local repo directory
dnf download --resolve --destdir=/var/www/html/repo vsftpd
createrepo_c /var/www/html/repo

chmod -R 755 /var/www/html/repo
restorecon -Rv /var/www/html/repo &>/dev/null || true

systemctl enable --now httpd
firewall-cmd --permanent --add-service=http &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[setup] 2/2: Simulating offline environment and staging /var/ftp/pub on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

# Reset any previous vsftpd state and remove package so learner installs from local repo
systemctl disable --now vsftpd 2>/dev/null || true
dnf remove -y vsftpd &>/dev/null || true
firewall-cmd --permanent --remove-service=ftp 2>/dev/null || true
firewall-cmd --reload &>/dev/null || true

# Back up and disable existing .repo files to simulate no internet access
mkdir -p /etc/yum.repos.d/disabled-bak
find /etc/yum.repos.d -maxdepth 1 -type f -name '*.repo' -exec mv -t /etc/yum.repos.d/disabled-bak/ {} +
dnf clean all &>/dev/null || true

# Stage anonymous download directory and sample file
mkdir -p /var/ftp/pub/releases
cat <<'DATA' > /var/ftp/pub/releases/exam-manifest.txt
status=READY
repo=http://192.168.56.102/repo/
node=serverb
DATA
chmod 755 /var/ftp /var/ftp/pub /var/ftp/pub/releases
chmod 644 /var/ftp/pub/releases/exam-manifest.txt
restorecon -Rv /var/ftp &>/dev/null || true

echo "[setup] Offline exam lab ready. Run: rhcsa-lab task ftp-exam-sim"
REMOTE
