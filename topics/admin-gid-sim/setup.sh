#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing serverb for admin-gid-sim..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

# Clean up any prior run so the group can be created fresh
if getent group admin &>/dev/null; then
    groupdel admin 2>/dev/null || true
fi

# Ensure GID 600 is not already occupied
if getent group 600 &>/dev/null; then
    CONFLICT=$(getent group 600 | cut -d: -f1)
    echo "[setup] WARNING: GID 600 is already used by group '$CONFLICT'." >&2
    exit 1
fi

echo "[setup] Ready. Run: rhcsa-lab task admin-gid-sim"
REMOTE
