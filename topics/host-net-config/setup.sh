#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing serverb for host-net-config simulation..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

# Save current hostname so reset.sh can restore it
hostnamectl --static > /root/.orig_hostname.bak 2>/dev/null || echo "serverb" > /root/.orig_hostname.bak

# Clean any leftover values from prior runs
DEV_B=$(ip -4 -o addr show | awk '/192\.168\.56\.103/ {print $2; exit}')
CON_B=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_B" '$2==d {print $1; exit}')

nmcli con mod "$CON_B" -ipv4.addresses 172.24.40.40/24 2>/dev/null || true
nmcli con mod "$CON_B" -ipv4.gateway 172.24.40.1 2>/dev/null || true
nmcli con mod "$CON_B" -ipv4.dns 172.24.40.1 2>/dev/null || true
nmcli con up "$CON_B" &>/dev/null || true

echo "[setup] serverb is ready. Run: rhcsa-lab task host-net-config"
REMOTE
