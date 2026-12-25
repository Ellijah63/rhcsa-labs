#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
    local desc="$1"
    local cmd="$2"
    if ssh -o BatchMode=yes serverb "$cmd" &>/dev/null; then
        echo "  [PASS] [serverb] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] [serverb] $desc"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Verifying: Hostname, IP, Gateway & DNS on serverb ==="

# 1. Hostname
check "Active (transient/static) hostname is station.domain40.example.com" \
    "[ \"\$(hostnamectl --static)\" = 'station.domain40.example.com' ] && [ \"\$(hostname)\" = 'station.domain40.example.com' ]"
check "/etc/hostname contains station.domain40.example.com" \
    "grep -qx 'station.domain40.example.com' /etc/hostname"

# 2. IP Address (live + persistent)
check "Live IPv4 address 172.24.40.40/24 is assigned" \
    "ip -4 addr show | grep -q '172.24.40.40/24'"
check "Persistent NM profile contains 172.24.40.40/24" \
    "nmcli -t -f NAME con show --active | xargs -r -I{} nmcli -t -f ipv4.addresses con show \"{}\" | grep -q '172.24.40.40/24'"
check "Management IP 192.168.56.103/24 is still intact" \
    "ip -4 addr show | grep -q '192.168.56.103/24'"

# 3. Gateway (persistent)
check "Persistent NM profile has gateway 172.24.40.1" \
    "nmcli -t -f NAME con show --active | xargs -r -I{} nmcli -t -f ipv4.gateway con show \"{}\" | grep -qx 'ipv4.gateway:172.24.40.1'"

# 4. DNS (persistent)
check "Persistent NM profile has DNS 172.24.40.1" \
    "nmcli -t -f NAME con show --active | xargs -r -I{} nmcli -t -f ipv4.dns con show \"{}\" | grep -q '172.24.40.1'"
check "/etc/resolv.conf includes nameserver 172.24.40.1" \
    "grep -qE '^nameserver[[:space:]]+172\.24\.40\.1$' /etc/resolv.conf"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
