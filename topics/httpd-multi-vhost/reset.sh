#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning httpd-multi-vhost artifacts..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
systemctl disable --now httpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=http 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true
rm -rf /srv/www/docs /srv/www/api /etc/httpd/conf.d/docs.conf /etc/httpd/conf.d/api.conf
sed -i '/docs\.lab\.example\.com/d;/api\.lab\.example\.com/d' /etc/hosts
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
sed -i '/docs\.lab\.example\.com/d;/api\.lab\.example\.com/d' /etc/hosts
REMOTE

echo "[reset] Clean."
