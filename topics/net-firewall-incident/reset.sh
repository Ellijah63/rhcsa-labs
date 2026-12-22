#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning INC-4092 artifacts from servera and serverb..."

ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
systemctl stop metrics-feed.service 2>/dev/null || true
systemctl disable metrics-feed.service 2>/dev/null || true
rm -rf /opt/metrics-feed /etc/systemd/system/metrics-feed.service
systemctl daemon-reload

DEV_A=$(ip -4 -o addr show | awk '/192\.168\.56\.102/ {print $2; exit}')
CON_A=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_A" '$2==d {print $1; exit}')
nmcli con mod "$CON_A" -ipv4.addresses 192.168.56.210/24 2>/dev/null || true
nmcli con up "$CON_A" &>/dev/null || true

sed -i '/metrics\.internal\.lab/d; /collector\.internal\.lab/d' /etc/hosts
firewall-cmd --permanent --remove-port=9090/tcp &>/dev/null || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.168.56.220/32" port port="9090" protocol="tcp" accept' &>/dev/null || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.168.56.220/32" port port="9090" protocol="tcp" reject' &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
