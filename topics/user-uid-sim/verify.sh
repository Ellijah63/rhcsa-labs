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

echo "=== Verifying: Create User with Specific UID & Password on servera ==="

check "User 'elena' exists" \
    "id elena"
check "User 'elena' has UID 4321" \
    "[ \"\$(id -u elena)\" -eq 4321 ]"
check "User 'elena' password matches Pass4321!" \
    "python3 -c 'import crypt, spwd; h=spwd.getspnam(\"elena\").sp_pwdp; assert crypt.crypt(\"Pass4321!\", h) == h'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
