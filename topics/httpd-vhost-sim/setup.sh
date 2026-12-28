#!/usr/bin/env bash
set -euo pipefail

echo "[setup] 1/2: Staging released page on servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q httpd &>/dev/null || dnf install -y httpd
rpm -q curl &>/dev/null || dnf install -y curl

rm -rf /var/www/html/releases
mkdir -p /var/www/html/releases

cat <<'HTML' > /var/www/html/releases/landing.html
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>Portal Release</title></head>
<body>
  <h1>RHCSA-HTTP-PORTAL-OK-2027</h1>
  <p>Served from portal.lab.example.com on serverb.</p>
</body>
</html>
HTML

chmod -R 755 /var/www/html/releases
restorecon -Rv /var/www/html/releases &>/dev/null || true

systemctl enable --now httpd
firewall-cmd --permanent --add-service=http &>/dev/null || true
firewall-cmd --reload &>/dev/null || true

# Ensure /etc/hosts resolves portal.lab.example.com -> serverb
sed -i '/portal\.lab\.example\.com/d' /etc/hosts
echo "192.168.56.103 portal.lab.example.com" >> /etc/hosts
REMOTE

echo "[setup] 2/2: Cleaning previous httpd-vhost-sim state on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

systemctl disable --now httpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=http 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true
rm -rf /var/www/html/portal /etc/httpd/conf.d/portal.conf

sed -i '/portal\.lab\.example\.com/d' /etc/hosts
echo "192.168.56.103 portal.lab.example.com" >> /etc/hosts

echo "[setup] Ready. Run: rhcsa-lab task httpd-vhost-sim"
REMOTE
