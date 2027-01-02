#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing serverb for kernel-upgrade-sim..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

rm -f /var/tmp/default-kernel.txt
cp -n /etc/dnf/dnf.conf /etc/dnf/dnf.conf.labbak 2>/dev/null || true
cp -n /etc/default/grub /etc/default/grub.labbak 2>/dev/null || true

# Temporarily set GRUB_TIMEOUT=1 so the learner must increase it for menu selection
if grep -q '^GRUB_TIMEOUT=' /etc/default/grub; then
    sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=1/' /etc/default/grub
else
    echo 'GRUB_TIMEOUT=1' >> /etc/default/grub
fi

echo "[setup] Ready. Current running kernel: $(uname -r)"
echo "[setup] Run: rhcsa-lab task kernel-upgrade-sim"
REMOTE
