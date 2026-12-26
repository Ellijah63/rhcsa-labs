#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing find-copy-sim artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail
rm -rf /opt/audits /var/tmp/claire-seed /etc/claire-notes.conf /usr/local/share/claire-report.txt
echo "[reset] Clean."
REMOTE
