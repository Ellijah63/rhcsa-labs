#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing grep-filter-sim artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
rm -f /etc/app-events.log /tmp/critical-events.log
echo "[reset] Clean."
REMOTE
