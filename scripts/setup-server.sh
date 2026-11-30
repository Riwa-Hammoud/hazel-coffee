#!/usr/bin/env bash
# One-time server setup, run before the session: Docker + Compose, Git, Nginx, ~/.env.
set -euo pipefail

sudo apt-get update
sudo apt-get install -y docker.io docker-compose-v2 git nginx curl

# Docker without sudo (applies after next login).
sudo usermod -aG docker "$USER"

# No default site: Nginx stays quiet until the demo adds one.
sudo rm -f /etc/nginx/sites-enabled/default
sudo systemctl enable --now docker
sudo systemctl reload nginx || true

# Secrets stay on the server, never in Git.
if [ ! -f "$HOME/.env" ]; then
  read -rsp "Resend API key (starts with re_): " RESEND_API_KEY; echo
  read -rp  "MAIL_TO (your Resend account email): " MAIL_TO
  umask 077
  printf 'RESEND_API_KEY=%s\nMAIL_TO=%s\n' "$RESEND_API_KEY" "$MAIL_TO" > "$HOME/.env"
  echo "Wrote ~/.env (readable only by you)."
else
  echo "~/.env already exists, leaving it alone."
fi

# Keep the reset script outside the clone, which gets deleted.
cp "$(dirname "$0")/reset-server.sh" "$HOME/reset-server.sh"

# Pre-pull so the live build doesn't wait on the network.
sudo docker pull node:22-alpine

echo
echo "Done. Log out and back in so the docker group applies, then check:"
echo "  docker --version && docker compose version && nginx -v"
