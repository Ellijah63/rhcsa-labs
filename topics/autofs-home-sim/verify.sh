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

echo "=== Verifying: Autofs Wildcard Home Directories on serverb ==="

check "autofs package is installed" serverb \
    "rpm -q autofs"
check "autofs service is enabled and active" serverb \
    "systemctl is-enabled autofs && systemctl is-active autofs"
check "Master map configures /netusers indirect mount" serverb \
    "grep -rE '^[[:space:]]*/netusers[[:space:]]+/etc/auto\.netusers' /etc/auto.master /etc/auto.master.d/*.autofs 2>/dev/null"
check "/etc/auto.netusers uses wildcard (*) and ampersand (&) syntax" serverb \
    "grep -qE '^[[:space:]]*\*[[:space:]]+.*192\.168\.56\.102:/srv/netusers/&' /etc/auto.netusers"
check "No static /netusers entry in /etc/fstab" serverb \
    "! grep -qE '^[^#].*[[:space:]]/netusers' /etc/fstab"
check "Accessing /netusers/netuser10 mounts NFS share automatically" serverb \
    "grep -q 'NETUSER10-HOME-OK' /netusers/netuser10/.profile-marker"
check "Accessing /netusers/netuser11 mounts NFS share automatically" serverb \
    "grep -q 'NETUSER11-HOME-OK' /netusers/netuser11/.profile-marker"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
