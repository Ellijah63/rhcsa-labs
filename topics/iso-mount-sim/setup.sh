#!/usr/bin/env bash
set -euo pipefail

echo "[setup] 1/2: Building ISO9660 image and configuring vsftpd on servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q vsftpd &>/dev/null || dnf install -y vsftpd
rpm -q genisoimage &>/dev/null || rpm -q xorriso &>/dev/null || dnf install -y genisoimage || dnf install -y xorriso

mkdir -p /var/ftp/pub /tmp/boot-iso-src
echo "BOOT-ISO-VERIFIED-2027" > /tmp/boot-iso-src/README.txt

rm -f /var/ftp/pub/boot.iso
if command -v genisoimage &>/dev/null; then
    genisoimage -quiet -o /var/ftp/pub/boot.iso -J -R -V "BOOT_ISO" /tmp/boot-iso-src
elif command -v mkisofs &>/dev/null; then
    mkisofs -quiet -o /var/ftp/pub/boot.iso -J -R -V "BOOT_ISO" /tmp/boot-iso-src
elif command -v xorrisofs &>/dev/null; then
    xorrisofs -quiet -o /var/ftp/pub/boot.iso -J -R -V "BOOT_ISO" /tmp/boot-iso-src
else
    echo "ERROR: No ISO creation tool (genisoimage/mkisofs/xorrisofs) available." >&2
    exit 1
fi
chmod 644 /var/ftp/pub/boot.iso
rm -rf /tmp/boot-iso-src

cp -n /etc/vsftpd/vsftpd.conf /etc/vsftpd/vsftpd.conf.labbak 2>/dev/null || true
sed -i 's/^anonymous_enable=.*/anonymous_enable=YES/' /etc/vsftpd/vsftpd.conf
if ! grep -q '^anonymous_enable=' /etc/vsftpd/vsftpd.conf; then
    echo 'anonymous_enable=YES' >> /etc/vsftpd/vsftpd.conf
fi

systemctl enable --now vsftpd
systemctl restart vsftpd

firewall-cmd --permanent --add-service=ftp &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[setup] 2/2: Cleaning previous artifacts on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
umount -lf /media/cdrom 2>/dev/null || true
sed -i '/\/media\/cdrom/d' /etc/fstab 2>/dev/null || true
rm -f /root/boot.iso
systemctl daemon-reload 2>/dev/null || true
echo "[setup] Ready. Run: rhcsa-lab task iso-mount-sim"
REMOTE
