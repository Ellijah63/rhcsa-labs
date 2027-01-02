#!/usr/bin/env bash
set -euo pipefail

echo "[reset] Restoring /etc/dnf/dnf.conf and /etc/default/grub on serverb..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail
rm -f /var/tmp/default-kernel.txt
if [ -f /etc/dnf/dnf.conf.labbak ]; then
    mv -f /etc/dnf/dnf.conf.labbak /etc/dnf/dnf.conf
fi
if [ -f /etc/default/grub.labbak ]; then
    mv -f /etc/default/grub.labbak /etc/default/grub
    grub2-mkconfig -o /boot/grub2/grub.cfg &>/dev/null || true
fi
REMOTE

echo "[reset] Clean."
