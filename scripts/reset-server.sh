#!/usr/bin/env bash
# Resets the server to its pre-demo state, for rehearsals and demo day.
#
# Always removes: containers, the app image, the ~/hazel-coffee folder, any host Nginx demo config.
# Always keeps:   Docker, swap, firewall rules, pre-pulled base images.
#
# Usage:
#   bash ~/reset-server.sh                # keeps ~/.env and the TLS certificates
#   bash ~/reset-server.sh --wipe-certs   # also deletes the TLS certificates
#   bash ~/reset-server.sh --all          # also deletes the TLS certificates AND ~/.env
#
# Let's Encrypt allows only 5 certificates per week for the same domain, so use
# --wipe-certs / --all sparingly.
set -uo pipefail

APP_DIR="$HOME/hazel-coffee"
PROJECT="$(basename "$APP_DIR")"
MODE="${1:-}"

case "$MODE" in
  ""|--wipe-certs|--all) ;;
  *) echo "Unknown option: $MODE (use --wipe-certs or --all)"; exit 1 ;;
esac

# Containers, networks and the locally built image. Volumes are kept unless asked.
if [ -f "$APP_DIR/docker-compose.yml" ]; then
  (cd "$APP_DIR" && docker compose down --rmi local --remove-orphans) 2>/dev/null || true
fi

if [ "$MODE" = "--wipe-certs" ] || [ "$MODE" = "--all" ]; then
  docker volume rm "${PROJECT}_certbot_certs" "${PROJECT}_certbot_www" 2>/dev/null || true
  echo "TLS certificate volumes removed."
fi

if [ "$MODE" = "--all" ]; then
  rm -f "$HOME/.env"
  echo "~/.env removed."
fi

# Host Nginx, only if it was ever installed (it would fight the container for port 80).
sudo systemctl disable --now nginx 2>/dev/null || true
sudo rm -f /etc/nginx/sites-enabled/demo /etc/nginx/sites-available/demo

# Leave the folder first: this script is run from ~, but a shell may be inside the clone.
cd "$HOME" && rm -rf "$APP_DIR"
docker image prune -f >/dev/null 2>&1 || true

if [ "$MODE" = "--all" ]; then
  echo "Server fully reset. Recreate ~/.env before deploying (see the README)."
else
  echo "Server reset."
fi
echo "Next: git clone --branch stage-2 https://github.com/Riwa-Hammoud/hazel-coffee.git"