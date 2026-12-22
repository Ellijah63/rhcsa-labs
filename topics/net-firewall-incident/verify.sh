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

echo "=== Verifying: INC-4092 (nmcli & firewalld) ==="

# 1. NetworkManager persistent & live secondary IPs
check_a "Live secondary IP 192.168.56.210/24 is assigned" \
    "ip -4 addr show | grep -q '192.168.56.210/24'"
check_a "Persistent NM profile contains 192.168.56.210/24" \
    "nmcli -t -f NAME con show --active | xargs -r -I{} nmcli -t -f ipv4.addresses con show "{}" | grep -q '192.168.56.210/24'"
check_b "Live secondary IP 192.168.56.220/24 is assigned" \
    "ip -4 addr show | grep -q '192.168.56.220/24'"
check_b "Persistent NM profile contains 192.168.56.220/24" \
    "nmcli -t -f NAME con show --active | xargs -r -I{} nmcli -t -f ipv4.addresses con show "{}" | grep -q '192.168.56.220/24'"

# 2. Local static name resolution
check_a "metrics.internal.lab resolves to 192.168.56.210" \
    "getent hosts metrics.internal.lab | awk '{print \$1}' | grep -qx '192.168.56.210'"
check_a "collector.internal.lab resolves to 192.168.56.220" \
    "getent hosts collector.internal.lab | awk '{print \$1}' | grep -qx '192.168.56.220'"
check_b "metrics.internal.lab resolves to 192.168.56.210" \
    "getent hosts metrics.internal.lab | awk '{print \$1}' | grep -qx '192.168.56.210'"
check_b "collector.internal.lab resolves to 192.168.56.220" \
    "getent hosts collector.internal.lab | awk '{print \$1}' | grep -qx '192.168.56.220'"

# 3. Firewall policy
check_a "firewalld is active and enabled" \
    "systemctl is-active firewalld && systemctl is-enabled firewalld"
check_a "TCP 9090 is NOT broadly open via --list-ports" \
    "! firewall-cmd --permanent --list-ports | grep -qw '9090/tcp'"
check_a "Persistent rich rule accepts TCP 9090 from 192.168.56.220/32" \
    "firewall-cmd --permanent --list-rich-rules | grep -qE 'source address=\"192\.168\.56\.220(/32)?\".*port=\"9090\".*protocol=\"tcp\".*accept'"
check_a "No leftover reject/drop rich rule for 9090 from 192.168.56.220" \
    "! firewall-cmd --list-rich-rules | grep -qE '192\.168\.56\.220.*9090.*(reject|drop)'"
check_b "firewalld is active and enabled" \
    "systemctl is-active firewalld && systemctl is-enabled firewalld"
check_b "TCP 9090 is NOT exposed on serverb (runtime or permanent)" \
    "! firewall-cmd --list-ports | grep -qw '9090/tcp' && ! firewall-cmd --permanent --list-ports | grep -qw '9090/tcp'"

# 4. Service & End-to-End Connectivity
check_a "metrics-feed.service is enabled and active" \
    "systemctl is-enabled metrics-feed.service && systemctl is-active metrics-feed.service"
check_b "HTTP GET from 192.168.56.220 to metrics.internal.lab:9090/status succeeds" \
    "curl -sf --max-time 3 --interface 192.168.56.220 http://metrics.internal.lab:9090/status | grep -qx 'OK - INC-4092 RESOLVED'"
check_b "HTTP GET from 192.168.56.103 (wrong source IP) is blocked" \
    "! curl -sf --max-time 2 --interface 192.168.56.103 http://192.168.56.210:9090/status"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
