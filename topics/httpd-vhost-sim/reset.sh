#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning httpd-vhost-sim artifacts from servera and serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

systemctl disable --now httpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=http 2>/dev/null || true
firewall-cmd --reload 2>/dev/null || true
rm -rf /var/www/html/portal /etc/httpd/conf.d/portal.conf
sed -i '/portal\.lab\.example\.com/d' /etc/hosts
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rm -rf /var/www/html/releases
systemctl disable --now httpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=http &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
sed -i '/portal\.lab\.example\.com/d' /etc/hosts
REMOTE

echo "[reset] Clean."
