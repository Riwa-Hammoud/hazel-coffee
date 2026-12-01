# Hazel Coffee

A small coffee-shop website (Node.js + Express) with a contact form that sends
email through [Resend](https://resend.com). It is a demo project for university
students, used to show how a web app goes from a laptop to Docker, to a server,
to a domain with HTTPS.

## Requirements

- Node.js 22 or newer
- Docker with Compose (from `stage-1`)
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

Then run the site:

```bash
npm install
npm start
```

Open http://localhost:3000. Health check: http://localhost:3000/health

## Stages

Check out a tag to jump to a known state, for example `git checkout stage-1`.
`README.md` and `scripts/reset-server.sh` are in every stage.

| Tag | Contents |
| --- | --- |
| `stage-0` | the app, no Docker |
| `stage-1` | + `Dockerfile`, `docker-compose.yml`, `.dockerignore` |
| `stage-4` | + Nginx container on port 80 (`deploy/nginx.conf`) |
| `stage-5` | + HTTPS: `certbot` container and `deploy/nginx.http.conf` |

There is no `stage-2` or `stage-3`: deploying to the server and adding the DNS record
need no code change, so they use the `stage-1` code.
