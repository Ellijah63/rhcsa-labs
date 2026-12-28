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

echo "=== Verifying: HTTP Server & VirtualHost (portal.lab.example.com) ==="

check "httpd package is installed" serverb \
    "rpm -q httpd"
check "httpd service is enabled and active" serverb \
    "systemctl is-enabled httpd && systemctl is-active httpd"
check "Released page downloaded to /var/www/html/portal/index.html" serverb \
    "[ -f /var/www/html/portal/index.html ] && grep -q 'RHCSA-HTTP-PORTAL-OK-2027' /var/www/html/portal/index.html"
check "Apache VirtualHost configured for ServerName portal.lab.example.com" serverb \
    "grep -rE '^[[:space:]]*ServerName[[:space:]]+portal\.lab\.example\.com' /etc/httpd/conf/httpd.conf /etc/httpd/conf.d/*.conf"
check "Apache VirtualHost sets DocumentRoot /var/www/html/portal" serverb \
    "grep -rE '^[[:space:]]*DocumentRoot[[:space:]]+\"?/var/www/html/portal/?\"?' /etc/httpd/conf/httpd.conf /etc/httpd/conf.d/*.conf"
check "firewalld allows http service permanently and in runtime" serverb \
    "firewall-cmd --permanent --query-service=http && firewall-cmd --query-service=http"
check "Remote HTTP GET to http://portal.lab.example.com/ from servera succeeds" servera \
    "curl -sf --max-time 5 http://portal.lab.example.com/ | grep -q 'RHCSA-HTTP-PORTAL-OK-2027'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
