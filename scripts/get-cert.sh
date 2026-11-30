#!/usr/bin/env bash
# One-time: get a Let's Encrypt certificate, then switch Nginx to HTTPS.
# Usage: bash scripts/get-cert.sh you@example.com hazel.quick-site.net
set -euo pipefail
EMAIL="${1:?usage: get-cert.sh EMAIL DOMAIN}"
DOMAIN="${2:?usage: get-cert.sh EMAIL DOMAIN}"

# 1. Start with the HTTP-only config (no certificate needed yet).
NGINX_CONF=nginx.http.conf docker compose up -d --force-recreate hazel nginx

# 2. Prove we own the domain over port 80 and download the certificate.
docker compose run --rm --entrypoint certbot certbot certonly --webroot \
  --webroot-path /var/www/certbot \
  --email "$EMAIL" --agree-tos --no-eff-email -d "$DOMAIN"

# 3. Switch to the full HTTPS config and start the renewal loop.
docker compose up -d --force-recreate
echo "Done: https://$DOMAIN"