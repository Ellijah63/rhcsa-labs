#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for Users, Groups & Permissions lab..."

ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
set -euo pipefail

# Clean any leftover artifacts from previous runs
rm -rf /srv/devops-share /etc/sudoers.d/devops-journal
for u in alice bob carol; do
    if id "$u" &>/dev/null; then
        userdel -r "$u" 2>/dev/null || userdel "$u"
    fi
done
groupdel devops 2>/dev/null || true

# Ensure acl package is present
rpm -q acl &>/dev/null || dnf install -y acl

echo "[setup] servera is ready."
