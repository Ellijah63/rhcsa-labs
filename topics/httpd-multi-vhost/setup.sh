#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing serverb and servera for httpd-multi-vhost..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

systemctl disable --now httpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=http 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true
rm -rf /srv/www/docs /srv/www/api /etc/httpd/conf.d/docs.conf /etc/httpd/conf.d/api.conf

mkdir -p /srv/www/docs /srv/www/api
echo "<h1>DOCS-SITE-OK</h1>" > /srv/www/docs/index.html
echo "<h1>API-SITE-OK</h1>"  > /srv/www/api/index.html
chmod 755 /srv/www /srv/www/docs /srv/www/api
chmod 644 /srv/www/docs/index.html /srv/www/api/index.html

sed -i '/docs\.lab\.example\.com/d;/api\.lab\.example\.com/d' /etc/hosts
echo "192.168.56.103 docs.lab.example.com api.lab.example.com" >> /etc/hosts
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
sed -i '/docs\.lab\.example\.com/d;/api\.lab\.example\.com/d' /etc/hosts
echo "192.168.56.103 docs.lab.example.com api.lab.example.com" >> /etc/hosts
REMOTE

echo "[setup] Ready. Run: rhcsa-lab task httpd-multi-vhost"
