# Hazel Coffee: deployment demo, setup guide and live runbook

A small, real-looking website for a fictional coffee shop: about, menu, opening
hours and a **contact form that sends a real email** through Resend. The same
site travels from your laptop to a public domain, and after every step you run
the same check: open the site, send a message from a phone, watch the email arrive.

Replace these placeholders everywhere:

| Placeholder | Meaning |
| --- | --- |
| `<GITHUB_USER>` | your GitHub username |
| `<SERVER_IP>` | the Oracle VM's public IP |
| `demo.yourdomain.com` | your demo subdomain at Namecheap |
| `demo2.yourdomain.com` | the pre-created fallback subdomain |
| `~/.ssh/demo_key` | your dedicated demo private key (never commit it) |

## Stage tags

| Tag | What is in it | Used in |
| --- | --- | --- |
| `stage-0` | the site and the contact form (no Docker) | Act 0 on your laptop |
| `stage-1` | + `Dockerfile`, `docker-compose.yml`, `.dockerignore` | Act 1 |
| `stage-2` | + `scripts/`, this README | Act 2 (cloned onto the server) |
| `stage-3` | same code as `stage-2` (DNS is not code) | Act 3 |
| `stage-4` | + `deploy/demo.conf` (the Nginx config) | Act 4 (fetched on the server) |

If something breaks on your laptop, `git checkout stage-N` jumps to a known good state.

## How the pieces fit

- `src/`: the Express app, organized by layer:
  - `routes/` maps URLs to controllers (`GET /health`, `POST /api/contact`).
  - `controllers/` handle HTTP only: read the request, call a service, send the response.
  - `services/` hold the logic (contact flow, Resend mail, health status).
  - `models/` define and validate the data (`ContactMessage`).
  - `middlewares/` hold the `X-Served-By` header and the error handler.
  - `config/` reads environment settings; `utils/` holds shared helpers (`HttpError`, the in-memory `RateLimiter`).
- `public/`: the static site served by Express (`index.html`, plus `assets/`):
  - `css/styles.css`: all styles. Poppins is loaded from Google Fonts in `index.html`, so there are no local font files.
  - `js/`: ES modules by layer. `main.js` is the entry point, `api/` talks to the server (`contactApi.js`), `ui/` handles the page (`contactForm.js`, `navHighlight.js`).
  - `img/`: photos and icons.
- `Dockerfile` and `docker-compose.yml`: build the image and run the container (`docker compose up`).
- `/api/contact` validates the form, ignores bots (hidden honeypot field), limits each visitor to 5 messages per 10 minutes and the whole site to 30 per hour, then calls Resend.
- Every response carries an `X-Served-By` header and `/health` returns the hostname: that is how you prove *which machine* is answering, without changing the site's look.
- The Resend key lives only in environment variables (`.env` next to the code, on the server a copy of `~/.env`). Compose passes that file to the container (`env_file`). It is never in Git or in the Docker image.

---

## Part 0: Resend account (10 minutes, do this first)

1. Sign up at resend.com with the email where you want to receive messages.
2. Create an API key (sending access is enough). Copy it now; it is shown once.
3. Know the two free-plan limits: the test sender `onboarding@resend.dev` **only delivers to your own account email**, and the free plan allows **100 emails per day**. The site's rate limits exist to protect that quota from students trying the form.
4. Optional: verify your own domain in Resend (it adds DNS records in Namecheap) to send from a branded address. Not needed for the demo.

## Part 1: One-time setup (2 to 3 weeks before)

### 1. Run it on your laptop

```bash
cp .env.example .env        # then edit: paste your key, set MAIL_TO to your Resend account email
npm install
npm start                   # http://localhost:3000
```

Send a message through the form. The email should arrive within seconds (check spam the first time).
`curl localhost:3000/health` shows `"emailConfigured":true`.

### 2. Build and run the image on your laptop

```bash
docker compose up           # http://localhost:8080; builds the image the first time, add --build after code changes
```

Stop it with `Ctrl+C`, then `docker compose down`.

### 3. Put the code on GitHub

Create a **public** repo (nothing secret is in it; `.env` is ignored) and push everything including tags:

```bash
git remote add origin https://github.com/<GITHUB_USER>/deploy-demo.git
git push -u origin main --tags
```

### 4. Create the Oracle VM

1. Create an Always Free VM in your home region. Image: Ubuntu LTS. Shape: the AMD (x86) one if offered.
2. Create a **dedicated demo SSH key pair** and download the private key to `~/.ssh/demo_key`.
3. `chmod 600 ~/.ssh/demo_key` (Mac/Linux). On Windows use the OpenSSH that ships with Windows 10 and later, or WSL.
4. In the console, open ports **22, 80, 8080** in the VCN security list (Ingress rules, source `0.0.0.0/0`, TCP).
5. If creation fails with "out of host capacity", retry at different times of day.

### 5. Prepare the server

```bash
eval "$(ssh-agent -s)" && ssh-add ~/.ssh/demo_key
ssh ubuntu@<SERVER_IP>
```

On the server:

```bash
git clone --branch stage-2 https://github.com/<GITHUB_USER>/deploy-demo.git ~/deploy-demo
bash ~/deploy-demo/scripts/setup-server.sh     # Docker, Git, Nginx, base image, asks for your Resend key
bash ~/deploy-demo/scripts/open-ports.sh       # opens 80 and 8080 inside the VM
exit
```

`setup-server.sh` asks for the Resend key (typing is hidden) and saves it to `~/.env` with owner-only permissions. It also copies `reset-server.sh` to `~`.

Log in again so the `docker` group applies, check `docker compose version` and `nginx -v`, then delete the setup clone so the live demo starts from nothing:

```bash
rm -rf ~/deploy-demo
```

### 6. Namecheap DNS

1. Namecheap: **Domain List, Manage, Advanced DNS**. The domain's nameservers must be Namecheap BasicDNS or PremiumDNS; otherwise records here are ignored.
2. Add **A Record**: Host `demo2`, Value `<SERVER_IP>`, lowest TTL. This is your **fallback**; create it now so it has propagated by the session.
3. Do **not** create `demo` yet. You create it live in Act 3.
4. Test the fallback later: `nslookup demo2.yourdomain.com`.

### 7. Rehearse on the clean server (twice, minimum)

Run Part 2 end to end, then reset:

```bash
ssh ubuntu@<SERVER_IP> 'bash ~/reset-server.sh'
```

Delete the `demo` DNS record in Namecheap between rehearsals so Act 3 is real. Record one full run-through as your backup.

---

## Part 2: Live runbook

Keep this on a second device. Type short commands live; paste long ones.

**The same check at every stage:** open the site, send a message from your phone, show the email arriving on screen or on the phone.

### Act 0: Kickoff (laptop)

```bash
git checkout stage-0
npm install && npm start     # your .env was created in Part 1
```

Open `localhost:3000`. Ask: who can open this right now? Send a message; the email arrives. "It works, but only on my machine."

### Act 1: Docker (laptop)

```bash
git checkout stage-1
cat Dockerfile                       # read it line by line
cat docker-compose.yml               # then this one
mv .env .env.off && touch .env       # empty secrets for a moment
docker compose up --build
```

Open `localhost:8080` (container port 3000, published on 8080) and send a message: it shows **"Email is not configured on this server yet."** Ask why. (The container only gets what we pass in: configuration and secrets come from `env_file` at run time, never from the image.) Stop it with `Ctrl+C` and bring the secrets back:

```bash
mv -f .env.off .env
docker compose up
curl localhost:8080/health          # "emailConfigured": true
```

Send a message again: the email arrives. Teaching beat: secrets are passed *in* at run time, never baked into the image.

The **volunteer**: a student without Node pulls your code, runs `touch .env` and `docker compose up` on their laptop (empty `.env`, so never give anyone your key). The site loads and works; only the form says "not configured", which is expected and reinforces the lesson. Alternatively, run it yourself on a second machine.

### Act 2: Server (SSH)

```bash
ssh ubuntu@<SERVER_IP>
whoami && pwd && uname -a && docker --version
cut -d= -f1 ~/.env                   # shows variable NAMES only, never the values
git clone --branch stage-2 https://github.com/<GITHUB_USER>/deploy-demo.git
cd deploy-demo
cp ~/.env .                          # the secrets file setup-server.sh created
docker compose up -d
curl localhost:8080/health
```

In a browser: `http://<SERVER_IP>:8080`. Point at `"host"` in `/health` (or the `X-Served-By` header in dev tools): it is the server's hostname, not your laptop's. Ask a student to open it on their phone and send a message. The email arrives.

Break on purpose: `docker compose stop`, refresh (down), `docker compose start`.

### Act 3: DNS (Namecheap, then terminal)

1. Namecheap, Advanced DNS, **Add New Record**: type A Record, Host `demo`, Value `<SERVER_IP>`, lowest TTL. Save (the green tick).
2. In a terminal: `nslookup demo.yourdomain.com`.
3. If it has not propagated yet, say so and show `demo2.yourdomain.com` (already resolving). Explain TTL.
4. Open `http://demo.yourdomain.com:8080` and send a message. Same site, now with a name.

### Act 4: Nginx (SSH)

```bash
git fetch --tags && git checkout stage-4        # brings in deploy/demo.conf
nano deploy/demo.conf                            # set server_name to your subdomain
sudo cp deploy/demo.conf /etc/nginx/sites-available/demo
sudo ln -s /etc/nginx/sites-available/demo /etc/nginx/sites-enabled/demo
sudo nginx -t
sudo systemctl reload nginx
```

Open `http://demo.yourdomain.com` (no port) and send a message. Everything works exactly as before.

Optional closing touch: make Nginx the only way in. In the Oracle console, delete the ingress rule for port 8080. `http://<SERVER_IP>:8080` stops working; the domain still does.

### If something fails

| Symptom | Check |
| --- | --- |
| Page times out | Oracle console ingress rule, then `sudo iptables -L INPUT -n --line-numbers` |
| Form says "Email is not configured" | Empty `RESEND_API_KEY` / `MAIL_TO` in the `.env` next to `docker-compose.yml` (on the server: `cp ~/.env .`); check `curl localhost:8080/health` |
| Compose says "env file ... not found" | No `.env` next to `docker-compose.yml`: `cp .env.example .env` (server: `cp ~/.env .`) |
| Form says "couldn't send" (502) | `docker compose logs hazel`; Resend 403 means `MAIL_TO` is not your Resend account email |
| Email never arrives | Check spam; open the Resend dashboard logs; confirm the 100/day free limit is not used up |
| Form says "Too many messages" | Built-in protection; wait a few minutes, or `docker compose restart` |
| `docker: permission denied` | Log out and back in (docker group), or prefix with `sudo` |
| Nginx shows 502 | `docker compose ps` (is the app up?), `curl localhost:8080/health` |
| Nginx shows its welcome page | `sudo rm -f /etc/nginx/sites-enabled/default`, then reload |
| Domain does not resolve | Wait for TTL, use `demo2`, check Advanced DNS and nameserver type |
| Code change not showing | `docker compose up --build` |

---

## Part 3: After the session

1. **Delete the Resend API key** in the Resend dashboard (the key was entered on a server students saw the IP of).
2. Terminate the Oracle VM (a day later is fine).
3. Delete the `demo` and `demo2` A records in Namecheap.
4. Delete the demo SSH key pair and `~/.ssh/demo_key`.
