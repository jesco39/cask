#!/bin/bash
# Deploy cask to the GCP Compute Engine VM.
# Usage: ./deploy.sh <host-or-url> [ssh-user]
#
# Examples:
#   ./deploy.sh https://jesco39.com
#   ./deploy.sh jesco39.com
#   ./deploy.sh 34.56.78.90

set -euo pipefail

RAW_TARGET="${1:?Usage: ./deploy.sh <host-or-url> [ssh-user]}"
REMOTE_USER="${2:-jesco}"
APP_DIR="/opt/cask"

HOST=$(echo "$RAW_TARGET" | sed -E 's#^[a-z]+://##; s#/.*$##')

if [[ "$HOST" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    REMOTE_HOST="$HOST"
else
    REMOTE_HOST=$(dig +short "$HOST" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | tail -n1)
    if [ -z "$REMOTE_HOST" ]; then
        echo "Could not resolve $HOST to an IP" >&2
        exit 1
    fi
    echo "==> Resolved $HOST -> $REMOTE_HOST"
fi

REMOTE="$REMOTE_USER@$REMOTE_HOST"

GCE_KEY="$HOME/.ssh/google_compute_engine"
if [ -f "$GCE_KEY" ]; then
    ssh-add "$GCE_KEY" >/dev/null 2>&1 || true
fi

echo "==> Cross-compiling for Linux amd64..."
cd "$(dirname "$0")"
GOOS=linux GOARCH=amd64 go build -o cask-linux .

echo "==> Uploading files to ${REMOTE}:${APP_DIR}..."
scp cask-linux "${REMOTE}:/tmp/cask"
ssh "$REMOTE" "sudo mv /tmp/cask ${APP_DIR}/cask && sudo chmod +x ${APP_DIR}/cask"
rm -f cask-linux

scp -r templates "${REMOTE}:/tmp/cask-templates"
scp -r static "${REMOTE}:/tmp/cask-static"
ssh "$REMOTE" "sudo rm -rf ${APP_DIR}/templates ${APP_DIR}/static && \
    sudo mv /tmp/cask-templates ${APP_DIR}/templates && \
    sudo mv /tmp/cask-static ${APP_DIR}/static"

ssh "$REMOTE" "sudo chown -R cask:cask ${APP_DIR}"

echo "==> Restarting cask service..."
ssh "$REMOTE" "sudo systemctl restart cask"

echo "==> Service status:"
ssh "$REMOTE" "sudo systemctl status cask --no-pager" || true

echo ""
echo "==> Deploy complete! https://jesco39.com"
