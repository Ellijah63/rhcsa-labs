#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Restoring original /etc/chrony.conf on servera and serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
if [ -f /etc/chrony.conf.labbak ]; then
    mv -f /etc/chrony.conf.labbak /etc/chrony.conf
fi
systemctl restart chronyd 2>/dev/null || true
REMOTE

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
if [ -f /etc/chrony.conf.labbak ]; then
    mv -f /etc/chrony.conf.labbak /etc/chrony.conf
fi
firewall-cmd --permanent --remove-service=ntp &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
systemctl restart chronyd 2>/dev/null || true
REMOTE

echo "[reset] Clean."
