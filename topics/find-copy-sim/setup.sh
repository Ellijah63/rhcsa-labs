#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for find-copy-sim..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

# Ensure user claire exists (in case user-admin-sim was reset)
id claire &>/dev/null || useradd claire

# Clean previous run artifacts
rm -rf /opt/audits /var/tmp/claire-seed /etc/claire-notes.conf /usr/local/share/claire-report.txt
mkdir -p /var/tmp/claire-seed/nested /usr/local/share

# Seed files owned by claire in multiple locations
echo "audit-alpha" > /var/tmp/claire-seed/alpha.log
echo "audit-beta"  > /var/tmp/claire-seed/nested/beta.dat
echo "claire-note" > /etc/claire-notes.conf
echo "report-2027" > /usr/local/share/claire-report.txt

chown claire:claire /var/tmp/claire-seed/alpha.log \
                    /var/tmp/claire-seed/nested/beta.dat \
                    /etc/claire-notes.conf \
                    /usr/local/share/claire-report.txt

# Seed a decoy file NOT owned by claire
echo "decoy" > /var/tmp/claire-seed/decoy.log
chown root:root /var/tmp/claire-seed/decoy.log

echo "[setup] servera is ready. Run: rhcsa-lab task find-copy-sim"
REMOTE
