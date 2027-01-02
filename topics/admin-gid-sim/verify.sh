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

echo "=== Verifying: Group 'admin' with GID 600 on serverb ==="

check "Group 'admin' exists and resolves via getent" serverb \
    "getent group admin"
check "Group 'admin' has GID set to 600" serverb \
    "[ \"\$(getent group admin | cut -d: -f3)\" = '600' ]"
check "/etc/group contains exact entry for admin with GID 600" serverb \
    "grep -qE '^admin:[^:]*:600:' /etc/group"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
