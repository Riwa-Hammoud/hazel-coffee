# Deployment guide

Follow the stages in order. Each stage is a git tag: `git checkout stage-N`.

| Stage | What you do |
| --- | --- |
| 0 | Run the app on your laptop |
| 1 | Run it in Docker on your laptop |
| 2 | Run it on a server (public IP, port 8080) |
| 3 | Point a domain at the server (DNS, no code) |
| 4 | Add Nginx, the site is on port 80 |
| 5 | Add HTTPS with Let's Encrypt |

## Stage 0: run the app

You need Node.js 22+ and a [Resend](https://resend.com) API key.

```bash
cp .env.example .env
nano .env                 # RESEND_API_KEY=re_...   MAIL_TO=your Resend account email
npm i
npm start                 # http://localhost:3000
```

## Stage 1: Docker

`git checkout stage-1`

```bash
docker compose up -d      # http://localhost:8080
docker compose down       # to stop
```

## Stage 2: your own server

You need any Ubuntu server you can reach over SSH: a VPS, a cloud VM, or a machine of your own. It must have a **public IP** and an SSH key pair.

**Ports:** make sure **22, 80, 443 and 8080** are open, both in your provider's network/firewall rules and in the server's own firewall (for example `sudo ufw allow 80,443,8080/tcp`, or the equivalent `iptables` rules).

Connect:

```bash
ssh -i ~/.ssh/<your-key> <USER>@<SERVER_IP>
```

**First time on the server only:** install Git, Docker and Docker Compose.

```bash
sudo apt update
sudo apt install -y git
curl -fsSL https://get.docker.com | sudo sh      # installs Docker and Docker Compose
sudo usermod -aG docker $USER                    # then log out and ssh in again
docker --version && docker compose version && git --version
```

Deploy:

```bash
git clone https://github.com/Riwa-Hammoud/hazel-coffee.git
cd hazel-coffee
git checkout stage-1
cp .env.example .env
nano .env                                        # your Resend key and MAIL_TO
docker compose up -d --build
docker compose ps
docker compose logs
```

Open `http://<SERVER_IP>:8080`.

## Stage 3: domain (DNS)

No commands. At your domain provider, add an **A record**: host `@` (or a subdomain such as `demo`), value `<SERVER_IP>`.
Check it with `nslookup yourdomain.com`.

## Stage 4: Nginx

```bash
git checkout stage-4
docker compose up -d --build
docker compose ps
```

Nginx now runs as a container in front of the app. The site is on `http://yourdomain.com` (port 80); port 8080 is no longer published.
Nothing to change in the code yet.

## Stage 5: HTTPS

```bash
git checkout stage-5
```

**Change for your domain.** Replace `hazel.quick-site.net` with your domain in:

- `deploy/nginx.http.conf`: `server_name`
- `deploy/nginx.conf`: both `server_name` lines and both `ssl_certificate` / `ssl_certificate_key` paths
- `public/index.html`: the four `https://hazel.quick-site.net/...` links (`canonical`, `og:url`, `og:image`, `twitter:image`). They must be absolute and use your domain, or the link preview in WhatsApp has no image

Then:

```bash
# 1. start on HTTP only (the HTTPS config needs a certificate that does not exist yet)
NGINX_CONF=nginx.http.conf docker compose up -d --build

# 2. get the certificate
docker compose run --rm --entrypoint certbot certbot certonly \
  --webroot \
  -w /var/www/certbot \
  -d domain.com \
  --email YOUR_EMAIL \
  --agree-tos \
  --no-eff-email

# 3. switch to HTTPS
docker compose up -d --force-recreate
```

Open `https://yourdomain.com`. The `certbot` container renews the certificate automatically.

WhatsApp caches link previews. If you shared the link before the change, test with a new link such as `https://yourdomain.com/?v=2`.

## Start over

On the server, from the clone: `bash scripts/reset-server.sh`.
It removes containers, images, volumes (**including the certificates**), `~/.env` and the clone, and keeps Docker. Let's Encrypt allows only 5 certificates per week per domain.
