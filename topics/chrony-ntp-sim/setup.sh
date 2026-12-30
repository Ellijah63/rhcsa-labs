#!/usr/bin/env bash
set -euo pipefail

echo "[setup] 1/2: Configuring internal NTP server on servera..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q chrony &>/dev/null || dnf install -y chrony

cp -n /etc/chrony.conf /etc/chrony.conf.labbak 2>/dev/null || true

cat <<'CONF' > /etc/chrony.conf
driftfile /var/lib/chrony/drift
makestep 1.0 3
rtcsync
allow 192.168.56.0/24
local stratum 10
logdir /var/log/chrony
CONF

systemctl enable --now chronyd
systemctl restart chronyd

firewall-cmd --permanent --add-service=ntp &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[setup] 2/2: Preparing serverb (backing up /etc/chrony.conf)..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q chrony &>/dev/null || dnf install -y chrony

cp -n /etc/chrony.conf /etc/chrony.conf.labbak 2>/dev/null || true

# Seed a dummy unreachable pool so learner must replace it with servera
sed -i '/192\.168\.56\.102/d' /etc/chrony.conf
if ! grep -qE '^[[:space:]]*(pool|server)[[:space:]]' /etc/chrony.conf; then
    echo "pool 2.rhel.pool.ntp.org iburst" >> /etc/chrony.conf
fi

systemctl restart chronyd

echo "[setup] Ready. Run: rhcsa-lab task chrony-ntp-sim"
REMOTE
