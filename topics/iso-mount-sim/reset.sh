#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning iso-mount-sim artifacts from servera and serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
umount -lf /media/cdrom 2>/dev/null || true
sed -i '/\/media\/cdrom/d' /etc/fstab 2>/dev/null || true
rm -f /root/boot.iso
rmdir /media/cdrom 2>/dev/null || true
systemctl daemon-reload 2>/dev/null || true
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
rm -f /var/ftp/pub/boot.iso
if [ -f /etc/vsftpd/vsftpd.conf.labbak ]; then
    mv -f /etc/vsftpd/vsftpd.conf.labbak /etc/vsftpd/vsftpd.conf
fi
firewall-cmd --permanent --remove-service=ftp &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
systemctl restart vsftpd 2>/dev/null || true
REMOTE

echo "[reset] Clean."
