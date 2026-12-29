#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning ldap-auth-sim artifacts..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
systemctl disable --now sssd 2>/dev/null || true
rm -f /etc/sssd/sssd.conf /etc/openldap/cacerts/lab-ca.crt
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
rm -rf /var/www/html/certs /root/lab-ca.key
systemctl disable --now httpd 2>/dev/null || true
firewall-cmd --permanent --remove-service=http &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[reset] Clean."
