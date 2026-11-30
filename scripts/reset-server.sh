#!/usr/bin/env bash
# Resets the server to its pre-demo state for rehearsals.
set -uo pipefail

if [ -f ~/deploy-demo/docker-compose.yml ]; then
  (cd ~/deploy-demo && docker compose down --rmi local) 2>/dev/null || true
fi
docker rm -f deploy-demo-hazel-1 2>/dev/null || true
docker rmi deploy-demo-hazel 2>/dev/null || true

sudo rm -f /etc/nginx/sites-enabled/demo /etc/nginx/sites-available/demo
sudo systemctl reload nginx 2>/dev/null || true

rm -rf ~/deploy-demo

echo "Server reset (~/.env kept). Next: git clone --branch stage-2 <repo-url>"
