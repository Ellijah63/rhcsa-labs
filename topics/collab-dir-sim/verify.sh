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

echo "=== Verifying: Collaborative Directory (SGID) on servera ==="

check "/home/ops-team directory exists" \
    "[ -d /home/ops-team ]"
check "Group owner of /home/ops-team is 'sysops'" \
    "[ \"\$(stat -c '%G' /home/ops-team)\" = 'sysops' ]"
check "Permissions on /home/ops-team are 2770 (SGID + rwxrwx---)" \
    "[ \"\$(stat -c '%a' /home/ops-team)\" = '2770' ]"
check "New file created inside /home/ops-team inherits group 'sysops'" \
    "touch /home/ops-team/.sgid_test && [ \"\$(stat -c '%G' /home/ops-team/.sgid_test)\" = 'sysops' ] && rm -f /home/ops-team/.sgid_test"
check "New subdirectory created inside /home/ops-team inherits group 'sysops'" \
    "mkdir /home/ops-team/.sgid_dir_test && [ \"\$(stat -c '%G' /home/ops-team/.sgid_dir_test)\" = 'sysops' ] && rmdir /home/ops-team/.sgid_dir_test"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
