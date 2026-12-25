#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for user-admin-sim..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

for u in claire marcus derek; do
    if id "$u" &>/dev/null; then
        userdel -r "$u" 2>/dev/null || userdel "$u"
    fi
done
groupdel sysops 2>/dev/null || true

echo "[setup] servera is ready. Run: rhcsa-lab task user-admin-sim"
REMOTE
