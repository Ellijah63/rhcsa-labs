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

echo "=== Verifying: Locate & Copy Files by Owner on servera ==="

check "/opt/audits directory exists" \
    "[ -d /opt/audits ]"
check "alpha.log was copied to /opt/audits" \
    "[ -f /opt/audits/alpha.log ]"
check "beta.dat was copied to /opt/audits" \
    "[ -f /opt/audits/beta.dat ]"
check "claire-notes.conf was copied to /opt/audits" \
    "[ -f /opt/audits/claire-notes.conf ]"
check "claire-report.txt was copied to /opt/audits" \
    "[ -f /opt/audits/claire-report.txt ]"
check "Copied files preserve content and owner 'claire'" \
    "[ \"\$(stat -c '%U' /opt/audits/alpha.log)\" = 'claire' ] && [ \"\$(stat -c '%U' /opt/audits/beta.dat)\" = 'claire' ] && [ \"\$(stat -c '%U' /opt/audits/claire-notes.conf)\" = 'claire' ] && [ \"\$(stat -c '%U' /opt/audits/claire-report.txt)\" = 'claire' ]"
check "Decoy file (owned by root) was NOT copied to /opt/audits" \
    "[ ! -e /opt/audits/decoy.log ]"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
