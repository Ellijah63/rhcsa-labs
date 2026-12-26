#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for cron-schedule-sim..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q cronie &>/dev/null || dnf install -y cronie
systemctl enable --now crond

# Clean any leftover job or log file from prior runs
if crontab -u labbya -l &>/dev/null; then
    crontab -u labbya -l | grep -v 'daily-check\.log' | grep -v 'daily check ok' | crontab -u labbya - 2>/dev/null || crontab -u labbya -r 2>/dev/null || true
fi
rm -f /tmp/daily-check.log

echo "[setup] servera is ready. Run: rhcsa-lab task cron-schedule-sim"
REMOTE
