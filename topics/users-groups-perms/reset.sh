#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Removing Users, Groups & Permissions lab artifacts from servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
rm -rf /srv/devops-share /etc/sudoers.d/devops-journal
for u in alice bob carol; do
    if id "$u" &>/dev/null; then
        userdel -r "$u" 2>/dev/null || userdel "$u"
    fi
done
groupdel devops 2>/dev/null || true
echo "[reset] Clean."
