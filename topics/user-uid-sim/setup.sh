#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for user-uid-sim..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

if id elena &>/dev/null; then
    userdel -r elena 2>/dev/null || userdel elena
fi

echo "[setup] servera is ready. Run: rhcsa-lab task user-uid-sim"
REMOTE
