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

echo "=== Verifying: Filter Matching Lines (grep) on servera ==="

check "/tmp/critical-events.log exists" \
    "[ -f /tmp/critical-events.log ]"
check "Output contains exactly 3 matching lines" \
    "[ \"\$(wc -l < /tmp/critical-events.log)\" -eq 3 ]"
check "Matches are case-sensitive (lowercase 'critical' excluded)" \
    "! grep -q 'lowercase entry' /tmp/critical-events.log"
check "Content and line order match /etc/app-events.log exactly" \
    "diff -u <(grep 'CRITICAL' /etc/app-events.log) /tmp/critical-events.log"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
