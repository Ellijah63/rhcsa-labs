#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
    local desc="$1"
    local cmd="$2"
    if ssh -o BatchMode=yes servera "$cmd" &>/dev/null; then
        echo "  [PASS] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $desc"
        FAIL=$((FAIL + 1))
    fi
}

check_local() {
    local desc="$1"
    local cmd="$2"
    if eval "$cmd" &>/dev/null; then
        echo "  [PASS] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $desc"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Verifying: SELinux & firewalld (httpd on 8088) on servera ==="

# 1. SELinux mode
check "SELinux runtime mode is Enforcing" \
    "[ \"\$(getenforce)\" = 'Enforcing' ]"
check "SELinux persistent mode is enforcing in /etc/selinux/config" \
    "grep -qE '^SELINUX=enforcing$' /etc/selinux/config"

# 2. File contexts (persistent + applied)
check "Persistent fcontext rule for /srv/web8088 uses httpd_sys_content_t" \
    "semanage fcontext -l | grep -qE '/srv/web8088.*httpd_sys_content_t'"
check "/srv/web8088/index.html has live context httpd_sys_content_t" \
    "ls -Z /srv/web8088/index.html | grep -q 'httpd_sys_content_t'"

# 3. Port & firewalld
check "SELinux allows TCP 8088 as http_port_t" \
    "semanage port -l | awk '\$1==\"http_port_t\" && \$2==\"tcp\"' | grep -qw 8088"
check "firewalld allows 8088/tcp permanently" \
    "firewall-cmd --permanent --list-ports | grep -qw '8088/tcp'"
check "firewalld allows 8088/tcp at runtime" \
    "firewall-cmd --list-ports | grep -qw '8088/tcp'"

# 4. Boolean & service
check "Boolean httpd_can_network_connect is persistently ON" \
    "semanage boolean -l | grep -qE '^httpd_can_network_connect[[:space:]]+\(on[[:space:]]*,[[:space:]]*on\)'"
check "httpd service is enabled" \
    "systemctl is-enabled httpd"
check "httpd service is active (running)" \
    "systemctl is-active httpd"

# 5. End-to-end HTTP check from Fedora host
check_local "HTTP GET http://192.168.56.102:8088/ returns expected content" \
    "curl -sf --max-time 3 http://192.168.56.102:8088/ | grep -q 'RHCSA SELinux Lab OK on servera:8088'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
