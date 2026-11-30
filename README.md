# Hazel Coffee

A small coffee-shop website (Node.js + Express) with a contact form that sends
email through [Resend](https://resend.com). Used as the demo app for the
deployment session.

## Requirements

- Node.js 22 or newer
- Docker with Compose (for the container steps)
- A Resend API key (free plan is enough)

## Setup

```bash
cp .env.example .env
```

Edit `.env`:

```
RESEND_API_KEY=re_your_key_here
MAIL_TO=you@example.com     # must be your Resend account email on the free plan
```

## Run locally

```bash
npm install
npm start
```

Open http://localhost:3000. Health check: http://localhost:3000/health

## Run with Docker

```bash
docker compose up --build
```

Open http://localhost:8080. Stop with `Ctrl+C`, then `docker compose down`.

## Deploy to a server (Ubuntu)

```bash
git clone --branch stage-2 https://github.com/<GITHUB_USER>/deploy-demo.git
cd deploy-demo
bash scripts/setup-server.sh    # one time: Docker, Git, Nginx, saves ~/.env
bash scripts/open-ports.sh      # one time: opens ports 80 and 8080 in the VM
cp ~/.env .
docker compose up -d
```

The site is then on `http://<SERVER_IP>:8080`. To serve it on port 80, copy
`deploy/demo.conf` (stage-4) to `/etc/nginx/sites-available/demo`, set your
domain in `server_name`, link it into `sites-enabled`, then
`sudo nginx -t && sudo systemctl reload nginx`.

Also open ports 22, 80 and 8080 in your cloud provider's network rules.

## Git stages

Check out a tag to jump to a known state, for example `git checkout stage-2`.

| Tag | Contents |
| --- | --- |
| `stage-0` | the app, no Docker |
| `stage-1` | + `Dockerfile`, `docker-compose.yml`, `.dockerignore` |
| `stage-2` | + `scripts/`, this README, `RUNBOOK.md` |
| `stage-3` | same code as `stage-2` (DNS is not code) |
| `stage-4` | + `deploy/demo.conf` (Nginx config) |

The full step-by-step demo script is in `RUNBOOK.md`.
