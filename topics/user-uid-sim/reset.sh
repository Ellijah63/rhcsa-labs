#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing user-uid-sim artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

if id elena &>/dev/null; then
    userdel -r elena 2>/dev/null || userdel elena
fi

echo "[reset] Clean."
REMOTE
