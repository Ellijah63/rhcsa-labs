#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing 'admin' group from serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
if getent group admin &>/dev/null; then
    groupdel admin 2>/dev/null || true
fi
REMOTE

echo "[reset] Clean."
