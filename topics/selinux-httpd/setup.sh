#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Preparing servera for SELinux & firewalld lab..."

ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
set -euo pipefail

# Ensure required packages are installed
for pkg in httpd policycoreutils-python-utils firewalld curl; do
    rpm -q "$pkg" &>/dev/null || dnf install -y "$pkg"
done

# Ensure firewalld is running
systemctl enable --now firewalld

# Clean any leftover lab artifacts
rm -rf /srv/web8088 /etc/httpd/conf.d/web8088.conf
semanage port -d -t http_port_t -p tcp 8088 2>/dev/null || true
semanage fcontext -d '/srv/web8088(/.*)?' 2>/dev/null || true
firewall-cmd --permanent --remove-port=8088/tcp &>/dev/null || true
firewall-cmd --reload &>/dev/null || true
setsebool -P httpd_can_network_connect off 2>/dev/null || true

# Create custom web root with intentionally wrong SELinux context (var_t / default_t)
mkdir -p /srv/web8088
echo "RHCSA SELinux Lab OK on servera:8088" > /srv/web8088/index.html
chcon -R -t default_t /srv/web8088

# Configure httpd to listen on 8088 and serve /srv/web8088
cat <<'HTTPD' > /etc/httpd/conf.d/web8088.conf
Listen 8088
<VirtualHost *:8088>
    DocumentRoot /srv/web8088
    <Directory /srv/web8088>
        Require all granted
    </Directory>
</VirtualHost>
HTTPD

# Ensure SELinux is enforcing so the student actually has to solve the policy blocks
setenforce 1

# Leave httpd stopped/failed to simulate the broken state
systemctl stop httpd 2>/dev/null || true
systemctl disable httpd 2>/dev/null || true

echo "[setup] servera is ready (httpd intentionally broken on port 8088)."
