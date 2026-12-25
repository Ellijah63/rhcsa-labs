#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Staging root lockout incident on serverb..."
echo "[setup] WARNING: This will temporarily disable SSH login on serverb so you must use the VirtualBox console."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

UNKNOWN_PW=$(tr -dc 'A-Za-z0-9!@#' </dev/urandom | head -c 32)
echo "root:${UNKNOWN_PW}" | chpasswd

if [ -f /etc/sudoers.d/labbyb ]; then
    mv /etc/sudoers.d/labbyb /root/.labbyb.sudoers.bak
fi

if [ -f /root/.ssh/authorized_keys ]; then
    cp /root/.ssh/authorized_keys /root/.ssh/authorized_keys.bak
    rm -f /root/.ssh/authorized_keys
fi

grub2-editenv - set menu_auto_hide=0 2>/dev/null || true
sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=5/' /etc/default/grub
grub2-mkconfig -o /boot/grub2/grub.cfg &>/dev/null

setenforce 1

echo "[setup] serverb locked out. Rebooting serverb now..."
nohup bash -c 'sleep 2 && reboot' &>/dev/null &
REMOTE

echo "[setup] Done. Open the VirtualBox console window for serverb to begin recovery."
