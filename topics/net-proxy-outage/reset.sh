#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Cleaning INC-5118 artifacts from servera and serverb..."

ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
systemctl stop corp-status.service 2>/dev/null || true
systemctl disable corp-status.service 2>/dev/null || true
rm -rf /opt/corp-status /etc/systemd/system/corp-status.service
systemctl daemon-reload

DEV_A=$(ip -4 -o addr show | awk '/192\.168\.56\.102/ {print $2; exit}')
CON_A=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_A" '$2==d {print $1; exit}')
nmcli con mod "$CON_A" -ipv4.addresses 192.168.56.230/24 2>/dev/null || true
nmcli con up "$CON_A" &>/dev/null || true

firewall-cmd --permanent --remove-port=8080/tcp &>/dev/null || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.168.56.240/32" port port="8080" protocol="tcp" accept' &>/dev/null || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.168.56.240/32" port port="8080" protocol="tcp" drop' &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
EOF

ssh -o BatchMode=yes serverb 'bash -s' <<'EOF'
DEV_B=$(ip -4 -o addr show | awk '/192\.168\.56\.103/ {print $2; exit}')
CON_B=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_B" '$2==d {print $1; exit}')
nmcli con mod "$CON_B" -ipv4.addresses 192.168.56.240/24 2>/dev/null || true
nmcli con up "$CON_B" &>/dev/null || true

sed -i '/status\.corp\.lab/d' /etc/hosts
firewall-cmd --permanent --remove-port=8080/tcp &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
EOF

echo "[reset] Clean."
