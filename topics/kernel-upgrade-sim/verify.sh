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

echo "=== Verifying: Kernel Upgrade & Default Boot Selection on serverb ==="

check "dnf.conf keeps multiple kernels (installonly_limit >= 3)" serverb \
    "VAL=\$(grep -E '^[[:space:]]*installonly_limit[[:space:]]*=' /etc/dnf/dnf.conf | tail -n1 | cut -d= -f2 | tr -d ' '); [ -n \"\$VAL\" ] && [ \"\$VAL\" -ge 3 ]"
check "Currently running kernel package remains installed" serverb \
    "rpm -q kernel-\$(uname -r)"
check "/var/tmp/default-kernel.txt records a valid installed kernel path" serverb \
    "[ -f /var/tmp/default-kernel.txt ] && K=\$(cat /var/tmp/default-kernel.txt | tr -d '[:space:]') && [ -f \"\$K\" ]"
check "grubby --default-kernel matches /var/tmp/default-kernel.txt" serverb \
    "DEF=\$(grubby --default-kernel | tr -d '[:space:]'); REC=\$(cat /var/tmp/default-kernel.txt | tr -d '[:space:]'); [ \"\$DEF\" = \"\$REC\" ]"
check "GRUB_TIMEOUT in /etc/default/grub is set to 5 or higher" serverb \
    "T=\$(grep -E '^GRUB_TIMEOUT=' /etc/default/grub | tail -n1 | cut -d= -f2 | tr -d ' '); [ -n \"\$T\" ] && [ \"\$T\" -ge 5 ]"

echo "--------------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
