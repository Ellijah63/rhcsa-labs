#!/usr/bin/env bash
set -euo pipefail

echo "[setup] Staging INC-4092 across servera and serverb..."

# --- servera ---
ssh -o BatchMode=yes servera 'bash -s' <<'EOF'
set -euo pipefail

for pkg in firewalld python3 policycoreutils-python-utils curl; do
    rpm -q "$pkg" &>/dev/null || dnf install -y "$pkg"
done

systemctl enable --now firewalld

# Identify Host-Only interface/connection (the one holding 192.168.56.102)
DEV_A=$(ip -4 -o addr show | awk '/192\.168\.56\.102/ {print $2; exit}')
CON_A=$(nmcli -t -f NAME,DEVICE con show --active | awk -F: -v d="$DEV_A" '$2==d {print $1; exit}')

# Ensure clean starting state (remove secondary IP if present)
nmcli con mod "$CON_A" -ipv4.addresses 192.168.56.210/24 2>/dev/null || true
nmcli con up "$CON_A" &>/dev/null || true

# Clean /etc/hosts entries from previous runs
sed -i '/metrics\.internal\.lab/d; /collector\.internal\.lab/d' /etc/hosts

# Reset any previous firewall rich rules / port openings for 9090
firewall-cmd --permanent --remove-port=9090/tcp &>/dev/null || true
firewall-cmd --permanent --remove-rich-rule='rule family="ipv4" source address="192.168.56.220/32" port port="9090" protocol="tcp" accept' &>/dev/null || true
# Plant a realistic blocker rule from the "maintenance window"
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.168.56.220/32" port port="9090" protocol="tcp" reject' &>/dev/null || true
firewall-cmd --reload &>/dev/null

# Stage a tiny status service bound to 192.168.56.210:9090
mkdir -p /opt/metrics-feed
cat <<'PY' > /opt/metrics-feed/server.py
#!/usr/bin/env python3
from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/status":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(b"OK - INC-4092 RESOLVED\n")
        else:
            self.send_response(404)
            self.end_headers()
    def log_message(self, format, *args):
        return

HTTPServer(("192.168.56.210", 9090), Handler).serve_forever()
PY
chmod 755 /opt/metrics-feed/server.py

cat <<'UNIT' > /etc/systemd/system/metrics-feed.service
[Unit]
Description=Internal Metrics Status Feed
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=/usr/bin/python3 /opt/metrics-feed/server.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl stop metrics-feed.service 2>/dev/null || true
systemctl disable metrics-feed.service 2>/dev/null || true

# Plant an intentionally stale hosts entry
echo "192.168.56.250 metrics.internal.lab" >> /etc/hosts

echo "[setup] servera staged."
