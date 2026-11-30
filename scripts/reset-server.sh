#!/usr/bin/env bash
# Resets the server to its pre-demo state, for rehearsals and demo day.
#
# Always removes: containers, the app image, the ~/hazel-coffee folder, any host Nginx demo config.
# Always keeps:   Docker, swap, firewall rules, pre-pulled base images.
#
# Options (combine as needed):
#   --wipe-env     also delete ~/.env (certificates are kept)
#   --wipe-certs   also delete the TLS certificates (~/.env is kept)
#   --all          same as --wipe-env --wipe-certs
#
# Examples:
#   bash ~/reset-server.sh                  # keeps ~/.env and certificates
#   bash ~/reset-server.sh --wipe-env       # deletes ~/.env, keeps certificates
#   bash ~/reset-server.sh --all            # deletes both
#
# Let's Encrypt allows only 5 certificates per week for the same domain, so use
# --wipe-certs / --all sparingly.
set -uo pipefail

APP_DIR="$HOME/hazel-coffee"
PROJECT="$(basename "$APP_DIR")"
WIPE_ENV=0
WIPE_CERTS=0

for arg in "$@"; do
  case "$arg" in
    --wipe-env)   WIPE_ENV=1 ;;
    --wipe-certs) WIPE_CERTS=1 ;;
    --all)        WIPE_ENV=1; WIPE_CERTS=1 ;;
    *) echo "Unknown option: $arg (use --wipe-env, --wipe-certs or --all)"; exit 1 ;;
  esac
done

# Containers, networks and the locally built image. Volumes are kept unless asked.
if [ -f "$APP_DIR/docker-compose.yml" ]; then
  (cd "$APP_DIR" && docker compose down --rmi local --remove-orphans) 2>/dev/null || true
fi

if [ "$WIPE_CERTS" = 1 ]; then
  docker volume rm "${PROJECT}_certbot_certs" "${PROJECT}_certbot_www" 2>/dev/null || true
  echo "TLS certificate volumes removed."
fi

if [ "$WIPE_ENV" = 1 ]; then
  rm -f "$HOME/.env"
  echo "~/.env removed."
fi

# Host Nginx, only if it was ever installed (it would fight the container for port 80).
sudo systemctl disable --now nginx 2>/dev/null || true
sudo rm -f /etc/nginx/sites-enabled/demo /etc/nginx/sites-available/demo

# Leave the folder first: this script is run from ~, but a shell may be inside the clone.
cd "$HOME" && rm -rf "$APP_DIR"
docker image prune -f >/dev/null 2>&1 || true

echo "Server reset."
[ "$WIPE_ENV" = 1 ] && echo "Recreate ~/.env before deploying."
echo "Next: git clone --branch stage-2 https://github.com/Riwa-Hammoud/hazel-coffee.git"