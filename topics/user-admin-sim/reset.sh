#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing user-admin-sim artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

for u in claire marcus derek; do
    if id "$u" &>/dev/null; then
        userdel -r "$u" 2>/dev/null || userdel "$u"
    fi
done
groupdel sysops 2>/dev/null || true

echo "[reset] Clean."
REMOTE
