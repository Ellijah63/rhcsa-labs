#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Restoring original hostname and network config on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

if [ -f /root/.orig_hostname.bak ]; then
    ORIG_HOST=$(cat /root/.orig_hostname.bak)
    hostnamectl set-hostname "$ORIG_HOST"
    rm -f /root/.orig_hostname.bak
else
    hostnamectl set-hostname serverb
fi

DEV_B=$(ip -4 -o addr show | awk '/192\.168\.56\.103/ {print $2; exit}')
CON_B=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_B" '$2==d {print $1; exit}')

nmcli con mod "$CON_B" -ipv4.addresses 172.24.40.40/24 2>/dev/null || true
nmcli con mod "$CON_B" ipv4.gateway "" 2>/dev/null || true
nmcli con mod "$CON_B" ipv4.dns "" 2>/dev/null || true
nmcli con up "$CON_B" &>/dev/null || true

echo "[reset] Clean."
REMOTE
