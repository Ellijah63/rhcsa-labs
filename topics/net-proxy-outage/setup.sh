#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Staging INC-5118 across servera and serverb..."

# --- servera ---
ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
set -euo pipefail

for pkg in firewalld python3 curl; do
    rpm -q "$pkg" &>/dev/null || dnf install -y "$pkg"
done

systemctl enable --now firewalld

DEV_A=$(ip -4 -o addr show | awk '/192\.168\.56\.102/ {print $2; exit}')
CON_A=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_A" '$2==d {print $1; exit}')

# Remove any prior run IP
nmcli con mod "$CON_A" -ipv4.addresses 192.168.56.230/24 2>/dev/null || true
nmcli con up "$CON_A" &>/dev/null || true

# Clean previous firewalld rules for 8080
firewall-cmd --permanent --remove-port=8080/tcp &>/dev/null || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.168.56.240/32" port port="8080" protocol="tcp" accept' &>/dev/null || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.168.56.240/32" port port="8080" protocol="tcp" drop' &>/dev/null || true

# Plant a silent drop rule + broad port leftover
firewall-cmd --permanent --add-port=8080/tcp &>/dev/null || true
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.168.56.240/32" port port="8080" protocol="tcp" drop' &>/dev/null || true
firewall-cmd --reload &>/dev/null

# Stage backend service bound to wrong address (127.0.0.1 instead of 192.168.56.230)
mkdir -p /opt/corp-status
cat <<'PY' > /opt/corp-status/app.py
#!/usr/bin/env python3
from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(b"HEALTHY - INC-5118\n")
        else:
            self.send_response(404)
            self.end_headers()
    def log_message(self, format, *args):
        return

HTTPServer(("127.0.0.1", 8080), Handler).serve_forever()
PY
chmod 755 /opt/corp-status/app.py

cat <<'UNIT' > /etc/systemd/system/corp-status.service
[Unit]
Description=Corporate Status Endpoint
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=/usr/bin/python3 /opt/corp-status/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now corp-status.service

echo "[setup] servera staged."
EOF

# --- serverb ---
ssh -o BatchMode=yes serverb 'bash -s' <<'EOF'
set -euo pipefail

for pkg in firewalld curl; do
    rpm -q "$pkg" &>/dev/null || dnf install -y "$pkg"
done

systemctl enable --now firewalld

DEV_B=$(ip -4 -o addr show | awk '/192\.168\.56\.103/ {print $2; exit}')
CON_B=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_B" '$2==d {print $1; exit}')

nmcli con mod "$CON_B" -ipv4.addresses 192.168.56.240/24 2>/dev/null || true
nmcli con up "$CON_B" &>/dev/null || true

# Plant stale /etc/hosts entry
sed -i '/status\.corp\.lab/d' /etc/hosts
echo "192.168.56.239 status.corp.lab" >> /etc/hosts

# Simulate accidental port left open on client
firewall-cmd --permanent --add-port=8080/tcp &>/dev/null || true
firewall-cmd --reload &>/dev/null

echo "[setup] serverb staged."
EOF

echo "[setup] Incident INC-5118 is live. Run: rhcsa-lab task net-proxy-outage"
