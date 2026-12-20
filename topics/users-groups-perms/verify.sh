#!/usr/bin/env bash
set -euo pipefail

PASS=0
FAIL=0

check() {
    local desc="$1"
    local cmd="$2"
    if ssh -o BatchMode=yes servera "$cmd" &>/dev/null; then
        echo "  [PASS] $desc"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $desc"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Verifying: Users, Groups & Permissions on servera ==="

# 1. Group & Users
check "Group 'devops' exists with GID 4500" \
    "getent group devops | awk -F: '{print \$3}' | grep -qx 4500"
check "User 'alice' exists and is in 'devops'" \
    "id -nG alice | grep -qw devops"
check "User 'bob' exists and is in 'devops'" \
    "id -nG bob | grep -qw devops"
check "User 'carol' is NOT in 'devops'" \
    "id carol && ! id -nG carol | grep -qw devops"
check "User 'carol' has /sbin/nologin shell" \
    "getent passwd carol | awk -F: '{print \$7}' | grep -qx /sbin/nologin"
check "User 'alice' password max age is 60 and min age is 7" \
    "chage -l alice | grep -q 'Maximum.*: 60' && chage -l alice | grep -q 'Minimum.*: 7'"
check "User 'bob' account expires on 2027-06-30 (Jun 30, 2027)" \
    "chage -l bob | grep -q 'Jun 30, 2027'"

# 2. Collaborative Directory
check "/srv/devops-share owned by root:devops" \
    "[ \"\$(stat -c '%U:%G' /srv/devops-share)\" = 'root:devops' ]"
check "/srv/devops-share permissions are 3770 (SGID + Sticky + rwxrwx---)" \
    "[ \"\$(stat -c '%a' /srv/devops-share)\" = '3770' ]"

# 3. ACLs
check "/srv/devops-share/fstab.acl exists and owned by root:devops" \
    "[ -f /srv/devops-share/fstab.acl ] && [ \"\$(stat -c '%U:%G' /srv/devops-share/fstab.acl)\" = 'root:devops' ]"
check "ACL grants carol read-only (r--) on fstab.acl" \
    "getfacl -p /srv/devops-share/fstab.acl | grep -qx 'user:carol:r--'"
check "ACL denies bob write (r-- or ---) on fstab.acl" \
    "getfacl -p /srv/devops-share/fstab.acl | grep -qE '^user:bob:r?--$'"

# 4. Sudoers drop-in
check "/etc/sudoers.d/devops-journal exists and passes visudo -c" \
    "[ -f /etc/sudoers.d/devops-journal ] && visudo -cf /etc/sudoers.d/devops-journal"
check "devops group allowed NOPASSWD /usr/bin/journalctl in sudoers drop-in" \
    "grep -qE '^%devops[[:space:]]+ALL=\(ALL\)[[:space:]]+NOPASSWD:[[:space:]]*/usr/bin/journalctl$' /etc/sudoers.d/devops-journal"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
