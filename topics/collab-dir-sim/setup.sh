#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for collab-dir-sim..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

# Clean previous directory if present
rm -rf /home/ops-team

# Ensure group sysops exists (in case user-admin-sim was reset)
getent group sysops &>/dev/null || groupadd -g 5100 sysops

echo "[setup] servera is ready. Run: rhcsa-lab task collab-dir-sim"
REMOTE
