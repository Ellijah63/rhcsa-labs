#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
    local desc="$1"
    local host="$2"
    local cmd="$3"
    if ssh -o BatchMode=yes "$host" "$cmd" &>/dev/null; then
        echo "  [PASS] [$host] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] [$host] $desc"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Verifying: vsftpd Anonymous Download on serverb ==="

check "vsftpd package is installed" serverb \
    "rpm -q vsftpd"
check "vsftpd.conf has anonymous_enable=YES" serverb \
    "grep -qE '^[[:space:]]*anonymous_enable[[:space:]]*=[[:space:]]*YES' /etc/vsftpd/vsftpd.conf"
check "vsftpd service is enabled and active" serverb \
    "systemctl is-enabled vsftpd && systemctl is-active vsftpd"
check "firewalld allows ftp service permanently" serverb \
    "firewall-cmd --permanent --query-service=ftp"
check "firewalld allows ftp service live (runtime)" serverb \
    "firewall-cmd --query-service=ftp"
check "Test file exists in /var/ftp/pub/releases/build-info.txt" serverb \
    "[ -f /var/ftp/pub/releases/build-info.txt ]"
check "Remote anonymous FTP download from servera succeeds" servera \
    "curl -sf --max-time 5 ftp://192.168.56.103/pub/releases/build-info.txt | grep -q 'release=2027.1-rc1'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
