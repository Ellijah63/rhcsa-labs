#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Restoring normal SSH key & sudo access on serverb..."

ssh -o PreferredAuthentications=password,publickey serverb 'bash -s' <<'REMOTE'
set -euo pipefail

if [ -f /root/.labbyb.sudoers.bak ]; then
    mv /root/.labbyb.sudoers.bak /etc/sudoers.d/labbyb
fi

if [ -f /root/.ssh/authorized_keys.bak ]; then
    mv /root/.ssh/authorized_keys.bak /root/.ssh/authorized_keys
    chmod 600 /root/.ssh/authorized_keys
    restorecon -v /root/.ssh/authorized_keys &>/dev/null || true
fi

echo "[reset] serverb access restored."
REMOTE
