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

echo "=== Verifying: Multi-Site Apache VirtualHosts ==="

check "httpd is installed, enabled, and active" serverb \
    "rpm -q httpd && systemctl is-enabled httpd && systemctl is-active httpd"
check "Drop-in config for docs.lab.example.com exists under /etc/httpd/conf.d/" serverb \
    "grep -rE '^[[:space:]]*ServerName[[:space:]]+docs\.lab\.example\.com' /etc/httpd/conf.d/*.conf"
check "Drop-in config for api.lab.example.com exists under /etc/httpd/conf.d/" serverb \
    "grep -rE '^[[:space:]]*ServerName[[:space:]]+api\.lab\.example\.com' /etc/httpd/conf.d/*.conf"
check "SELinux context httpd_sys_content_t applied to /srv/www" serverb \
    "ls -Zd /srv/www/docs /srv/www/api | grep -q 'httpd_sys_content_t'"
check "firewalld allows http permanently and in runtime" serverb \
    "firewall-cmd --permanent --query-service=http && firewall-cmd --query-service=http"
check "Remote GET http://docs.lab.example.com/ returns DOCS-SITE-OK" servera \
    "curl -sf --max-time 5 http://docs.lab.example.com/ | grep -q 'DOCS-SITE-OK'"
check "Remote GET http://api.lab.example.com/ returns API-SITE-OK" servera \
    "curl -sf --max-time 5 http://api.lab.example.com/ | grep -q 'API-SITE-OK'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
