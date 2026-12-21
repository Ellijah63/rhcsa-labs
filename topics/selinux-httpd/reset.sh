#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing SELinux httpd lab artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
systemctl stop httpd 2>/dev/null || true
systemctl disable httpd 2>/dev/null || true
rm -rf /srv/web8088 /etc/httpd/conf.d/web8088.conf
semanage port -d -t http_port_t -p tcp 8088 2>/dev/null || true
semanage fcontext -d '/srv/web8088(/.*)?' 2>/dev/null || true
firewall-cmd --permanent --remove-port=8088/tcp &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
setsebool -P httpd_can_network_connect off 2>/dev/null || true
echo "[reset] Clean."
