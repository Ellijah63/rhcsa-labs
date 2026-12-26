#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing cron-schedule-sim artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

if crontab -u labbya -l &>/dev/null; then
    crontab -u labbya -l | grep -v 'daily-check\.log' | grep -v 'daily check ok' | crontab -u labbya - 2>/dev/null || crontab -u labbya -r 2>/dev/null || true
fi
rm -f /tmp/daily-check.log

echo "[reset] Clean."
REMOTE
