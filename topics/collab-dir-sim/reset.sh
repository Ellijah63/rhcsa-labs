#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing collab-dir-sim artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
rm -rf /home/ops-team
echo "[reset] Clean."
REMOTE
