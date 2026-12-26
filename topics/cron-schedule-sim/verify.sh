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

echo "=== Verifying: Scheduled Tasks (cron) on servera ==="

check "crond service is enabled and active" \
    "systemctl is-enabled crond && systemctl is-active crond"
check "User 'labbya' has a crontab" \
    "crontab -u labbya -l"
check "Crontab entry is scheduled for 09:45 daily (45 9 * * *)" \
    "crontab -u labbya -l | grep -vE '^[[:space:]]*#' | grep -qE '^[[:space:]]*45[[:space:]]+0?9[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+'"
check "Scheduled command runs echo \"daily check ok\" and appends to /tmp/daily-check.log" \
    "crontab -u labbya -l | grep -vE '^[[:space:]]*#' | grep -qE '45[[:space:]]+0?9[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*.*echo.*daily check ok.*>>[[:space:]]*/tmp/daily-check\.log'"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
