#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

echo "=== Verifying: GRUB Root Password Reset on serverb ==="
echo "Enter the new root password if prompted (or ensure key access is restored):"

check() {
    local desc="$1"
    local cmd="$2"
    if ssh -o PreferredAuthentications=password,publickey serverb "$cmd" &>/dev/null; then
        echo "  [PASS] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $desc"
        FAIL=$((FAIL + 1))
    fi
}

check "root login succeeds and returns uid=0" \
    "[ \"\$(id -u)\" -eq 0 ]"

check "root password matches ExamReset2027!" \
    "python3 -c 'import crypt, spwd; h=spwd.getspnam(\"root\").sp_pwdp; assert crypt.crypt(\"ExamReset2027!\", h) == h'"

check "SELinux is Enforcing" \
    "[ \"\$(getenforce)\" = 'Enforcing' ]"

check "No leftover /.autorelabel file remains after relabel" \
    "[ ! -f /.autorelabel ]"

check "System booted to multi-user.target" \
    "systemctl is-active multi-user.target"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
