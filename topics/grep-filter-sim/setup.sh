#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for grep-filter-sim..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rm -f /etc/app-events.log /tmp/critical-events.log

cat <<'DATA' > /etc/app-events.log
2026-12-26 08:00:01 INFO service=auth startup complete
2026-12-26 08:04:12 CRITICAL service=db connection pool exhausted
2026-12-26 08:05:30 WARN service=cache latency above threshold
2026-12-26 08:07:19 critical service=dev lowercase entry should not match
2026-12-26 08:11:44 INFO service=web worker pool scaled to 4
2026-12-26 08:15:02 CRITICAL service=storage disk quota exceeded on /var
2026-12-26 08:19:55 ERROR service=mail retry limit reached
2026-12-26 08:23:10 CRITICAL service=api gateway timeout from upstream
2026-12-26 08:28:40 INFO service=cron nightly job finished
DATA

chmod 644 /etc/app-events.log

echo "[setup] servera is ready. Run: rhcsa-lab task grep-filter-sim"
REMOTE
