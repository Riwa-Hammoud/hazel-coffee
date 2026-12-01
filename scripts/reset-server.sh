#!/usr/bin/env bash
# Starts over: returns the server to its pre-demo state, for rehearsals and demo day.
#
# Removes:   containers, Docker images, Docker volumes, TLS certificates,
#            ~/.env and the ~/hazel-coffee folder (including its .env), host Nginx.
# Preserves: Docker build cache, the Docker installation.
#
# Let's Encrypt allows only 5 certificates per week for the same domain, so avoid
# resetting more often than you need to once a certificate has been issued.
#
# Usage: bash reset-server.sh
set -uo pipefail

APP_DIR="$HOME/hazel-coffee"

# Stop the stack first. Compose refuses to run if the env_file is missing, even for "down".
if [ -f "$APP_DIR/docker-compose.yml" ]; then
  [ -f "$APP_DIR/.env" ] || touch "$APP_DIR/.env"
  (cd "$APP_DIR" && docker compose down --remove-orphans) >/dev/null 2>&1 || true
fi

# Containers, then the networks, images and volumes (including the certificates).
# The build cache is left alone on purpose: it makes the next build fast.
docker ps -aq | xargs -r docker rm -f >/dev/null 2>&1 || true
docker network prune -f >/dev/null 2>&1 || true
docker image prune -af >/dev/null 2>&1 || true
docker volume ls -q | xargs -r docker volume rm -f >/dev/null 2>&1 || true

# Host Nginx, if it was ever installed (it would fight the container for port 80).
sudo systemctl disable --now nginx 2>/dev/null || true
if dpkg -s nginx >/dev/null 2>&1 || dpkg -s nginx-common >/dev/null 2>&1; then
  sudo apt-get purge -y nginx nginx-common >/dev/null 2>&1 || true
  sudo apt-get autoremove -y >/dev/null 2>&1 || true
fi
sudo rm -rf /etc/nginx

# Secrets and code. Leave the folder first: a shell may be sitting inside it.
cd "$HOME" && rm -f "$HOME/.env" && rm -rf "$APP_DIR"

echo "Server reset: containers, images, volumes, certificates, ~/.env and ~/hazel-coffee removed."
echo "Docker and its build cache were kept. If your shell was inside ~/hazel-coffee, run: cd ~"
echo "Next: git clone --branch stage-2 https://github.com/Riwa-Hammoud/hazel-coffee.git"
