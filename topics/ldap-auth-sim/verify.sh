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

echo "=== Verifying: SSSD LDAP Authentication Config on serverb ==="

check "sssd and sssd-ldap packages are installed" serverb \
    "rpm -q sssd && rpm -q sssd-ldap"
check "CA certificate downloaded to /etc/openldap/cacerts/lab-ca.crt" serverb \
    "[ -f /etc/openldap/cacerts/lab-ca.crt ] && diff -q <(curl -sf http://192.168.56.102/certs/lab-ca.crt) /etc/openldap/cacerts/lab-ca.crt"
check "/etc/sssd/sssd.conf exists with 0600 permissions owned by root:root" serverb \
    "[ -f /etc/sssd/sssd.conf ] && [ \"\$(stat -c '%a %U:%G' /etc/sssd/sssd.conf)\" = '600 root:root' ]"
check "sssd.conf sets id_provider=ldap and auth_provider=ldap" serverb \
    "grep -qE '^[[:space:]]*id_provider[[:space:]]*=[[:space:]]*ldap' /etc/sssd/sssd.conf && grep -qE '^[[:space:]]*auth_provider[[:space:]]*=[[:space:]]*ldap' /etc/sssd/sssd.conf"
check "sssd.conf configures ldap_uri pointing to 192.168.56.102 and search base dc=lab,dc=example,dc=com" serverb \
    "grep -qE '^[[:space:]]*ldap_uri[[:space:]]*=[[:space:]]*ldaps?://192\.168\.56\.102' /etc/sssd/sssd.conf && grep -qE '^[[:space:]]*ldap_search_base[[:space:]]*=[[:space:]]*dc=lab,dc=example,dc=com' /etc/sssd/sssd.conf"
check "sssd.conf references the downloaded CA certificate" serverb \
    "grep -qE '^[[:space:]]*ldap_tls_cacert[[:space:]]*=[[:space:]]*/etc/openldap/cacerts/lab-ca\.crt' /etc/sssd/sssd.conf"
check "authselect profile is set to sssd" serverb \
    "authselect current | grep -q 'Profile ID: sssd'"
check "sssd service is enabled" serverb \
    "systemctl is-enabled sssd"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
