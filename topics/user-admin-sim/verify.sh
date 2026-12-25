#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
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

echo "=== Verifying: User & Group Administration on servera ==="

check "Group 'sysops' exists with GID 5100" \
    "getent group sysops | awk -F: '{print \$3}' | grep -qx '5100'"
check "User 'claire' exists" \
    "id claire"
check "User 'claire' belongs to supplementary group 'sysops'" \
    "id -nG claire | grep -qw sysops"
check "User 'marcus' exists" \
    "id marcus"
check "User 'marcus' belongs to supplementary group 'sysops'" \
    "id -nG marcus | grep -qw sysops"
check "User 'derek' exists" \
    "id derek"
check "User 'derek' is NOT in 'sysops'" \
    "! id -nG derek | grep -qw sysops"
check "User 'derek' has non-interactive shell (/sbin/nologin)" \
    "getent passwd derek | awk -F: '{print \$7}' | grep -qx '/sbin/nologin'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
