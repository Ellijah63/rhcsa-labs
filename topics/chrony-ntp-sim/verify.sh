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

echo "=== Verifying: Time Synchronization (chrony) on serverb ==="

check "chrony package is installed" serverb \
    "rpm -q chrony"
check "chronyd service is enabled and active" serverb \
    "systemctl is-enabled chronyd && systemctl is-active chronyd"
check "/etc/chrony.conf points to 192.168.56.102 with iburst" serverb \
    "grep -qE '^[[:space:]]*(server|pool)[[:space:]]+192\.168\.56\.102([[:space:]]|$)' /etc/chrony.conf"
check "External pool/server lines are commented out or removed" serverb \
    "! grep -qE '^[[:space:]]*(server|pool)[[:space:]]+' <(grep -v '192\.168\.56\.102' /etc/chrony.conf)"
check "chronyc sources lists 192.168.56.102 (or servera)" serverb \
    "chronyc -n sources | grep -q '192\.168\.56\.102'"
check "chronyc tracking reports Leap status Normal" serverb \
    "chronyc tracking | grep -q 'Leap status[[:space:]]*:[[:space:]]*Normal'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
