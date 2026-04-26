#!/bin/bash
# One-time VM setup for the cask service.
# Run on the VM: ssh <vm-ip> 'bash -s' < deploy/setup-vm.sh

set -euo pipefail

APP_DIR="/opt/cask"
SERVICE="cask"

echo "==> Creating $SERVICE user and $APP_DIR..."
id -u "$SERVICE" &>/dev/null || sudo useradd --system --shell /usr/sbin/nologin "$SERVICE"
sudo mkdir -p "$APP_DIR"
sudo chown "$SERVICE:$SERVICE" "$APP_DIR"

echo "==> Installing systemd unit..."
sudo tee /etc/systemd/system/cask.service > /dev/null << 'UNIT'
[Unit]
Description=cask personal website
After=network.target

[Service]
Type=simple
User=cask
Group=cask
WorkingDirectory=/opt/cask
ExecStart=/opt/cask/cask
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT

sudo systemctl daemon-reload
sudo systemctl enable "$SERVICE"

echo "==> Appending Caddy vhost block..."
CADDYFILE="/etc/caddy/Caddyfile"
if ! grep -qE '^jesco39\.com[[:space:]]*\{' "$CADDYFILE"; then
    sudo tee -a "$CADDYFILE" << 'CADDY'

jesco39.com {
    reverse_proxy localhost:8081
}
CADDY
    echo "Caddyfile updated — reloading Caddy..."
    sudo systemctl reload caddy
else
    echo "jesco39.com already present in Caddyfile, skipping."
fi

echo ""
echo "==> VM setup complete. Run ./deploy.sh jesco39.com to push the first build."
