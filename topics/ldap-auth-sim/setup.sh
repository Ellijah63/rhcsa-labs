#!/usr/bin/env bash
set -euo pipefail

echo "[setup] 1/2: Staging CA certificate on servera HTTP server..."

ssh -o BatchMode=yes servera 'bash -s' <<'REMOTE'
set -euo pipefail

rpm -q httpd &>/dev/null || dnf install -y httpd
rpm -q openssl &>/dev/null || dnf install -y openssl

rm -rf /var/www/html/certs
mkdir -p /var/www/html/certs

# Generate a self-signed lab CA cert for SSSD TLS configuration practice
openssl req -x509 -newkey rsa:2048 -nodes \
    -keyout /root/lab-ca.key \
    -out /var/www/html/certs/lab-ca.crt \
    -days 365 \
    -subj "/CN=lab-ca.lab.example.com/O=RHCSA-Lab" &>/dev/null

chmod 755 /var/www/html/certs
chmod 644 /var/www/html/certs/lab-ca.crt
restorecon -Rv /var/www/html/certs &>/dev/null || true

systemctl enable --now httpd
firewall-cmd --permanent --add-service=http &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
REMOTE

echo "[setup] 2/2: Preparing serverb for ldap-auth-sim..."

ssh -o BatchMode=yes serverb 'bash -s' <<'REMOTE'
set -euo pipefail

rm -f /etc/openldap/cacerts/lab-ca.crt
rm -f /etc/sssd/sssd.conf
mkdir -p /etc/openldap/cacerts
chmod 755 /etc/openldap/cacerts

echo "[setup] Ready. Run: rhcsa-lab task ldap-auth-sim"
REMOTE
