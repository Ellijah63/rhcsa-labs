#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check_a() {
    local desc="$1"
    local cmd="$2"
    if ssh -o BatchMode=yes servera "$cmd" &>/dev/null; then
        echo "  [PASS] [servera] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] [servera] $desc"
        FAIL=$((FAIL + 1))
    fi
}

check_b() {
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

echo "=== Verifying: INC-5118 (Multi-VM Network Outage) ==="

# 1. Addressing & Persistence
check_a "Live secondary IP 192.168.56.230/24 is assigned" \
    "ip -4 addr show | grep -q '192.168.56.230/24'"
check_a "Persistent NM profile contains 192.168.56.230/24" \
    "nmcli -t -f NAME con show --active | xargs -r -I{} nmcli -t -f ipv4.addresses con show \"{}\" | grep -q '192.168.56.230/24'"
check_b "Live secondary IP 192.168.56.240/24 is assigned" \
    "ip -4 addr show | grep -q '192.168.56.240/24'"
check_b "Persistent NM profile contains 192.168.56.240/24" \
    "nmcli -t -f NAME con show --active | xargs -r -I{} nmcli -t -f ipv4.addresses con show \"{}\" | grep -q '192.168.56.240/24'"

# 2. Name Resolution
check_b "status.corp.lab resolves to 192.168.56.230" \
    "getent hosts status.corp.lab | awk '{print \$1}' | grep -qx '192.168.56.230'"

# 3. Firewall Policy
check_a "firewalld is active and enabled" \
    "systemctl is-active firewalld && systemctl is-enabled firewalld"
check_a "TCP 8080 is NOT broadly open via --list-ports" \
    "! firewall-cmd --permanent --list-ports | grep -qw '8080/tcp'"
check_a "Persistent rich rule accepts TCP 8080 from 192.168.56.240/32" \
    "firewall-cmd --permanent --list-rich-rules | grep -qE 'source address=\"192\.168\.56\.240(/32)?\".*port=\"8080\".*protocol=\"tcp\".*accept'"
check_a "No leftover drop/reject rich rule for 8080 from 192.168.56.240" \
    "! firewall-cmd --list-rich-rules | grep -qE '192\.168\.56\.240.*8080.*(reject|drop)'"
check_b "firewalld is active and enabled" \
    "systemctl is-active firewalld && systemctl is-enabled firewalld"
check_b "TCP 8080 is NOT exposed on serverb (runtime or permanent)" \
    "! firewall-cmd --list-ports | grep -qw '8080/tcp' && ! firewall-cmd --permanent --list-ports | grep -qw '8080/tcp'"

# 4. Service & End-to-End Connectivity
check_a "corp-status.service is enabled and active" \
    "systemctl is-enabled corp-status.service && systemctl is-active corp-status.service"
check_b "HTTP GET from 192.168.56.240 to status.corp.lab:8080/health succeeds" \
    "curl -sf --max-time 3 --interface 192.168.56.240 http://status.corp.lab:8080/health | grep -qx 'HEALTHY - INC-5118'"
check_b "HTTP GET from 192.168.56.103 (wrong source IP) is blocked" \
    "! curl -sf --max-time 2 --interface 192.168.56.103 http://192.168.56.230:8080/health"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
