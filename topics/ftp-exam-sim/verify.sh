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

echo "=== Verifying: Offline Repo + Anonymous FTP (vsftpd) ==="

check "Local .repo file configured pointing to http://192.168.56.102/repo" serverb \
    "grep -rE '^[[:space:]]*baseurl[[:space:]]*=[[:space:]]*http://192\.168\.56\.102/repo/?' /etc/yum.repos.d/*.repo"
check "Local repo has gpgcheck=0 and enabled=1" serverb \
    "grep -rE '^[[:space:]]*gpgcheck[[:space:]]*=[[:space:]]*0' /etc/yum.repos.d/*.repo && grep -rE '^[[:space:]]*enabled[[:space:]]*=[[:space:]]*1' /etc/yum.repos.d/*.repo"
check "vsftpd package is installed" serverb \
    "rpm -q vsftpd"
check "vsftpd.conf enables anonymous access (anonymous_enable=YES)" serverb \
    "grep -qE '^[[:space:]]*anonymous_enable[[:space:]]*=[[:space:]]*YES' /etc/vsftpd/vsftpd.conf"
check "vsftpd service is enabled and active" serverb \
    "systemctl is-enabled vsftpd && systemctl is-active vsftpd"
check "firewalld allows ftp permanently and in runtime" serverb \
    "firewall-cmd --permanent --query-service=ftp && firewall-cmd --query-service=ftp"
check "Remote anonymous FTP download from servera succeeds" servera \
    "curl -sf --max-time 5 ftp://192.168.56.103/pub/releases/exam-manifest.txt | grep -q 'status=READY'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
