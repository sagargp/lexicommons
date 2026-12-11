# A copy on your own server, behind a reverse proxy

This fork can run Lexicommons as a container on a server of yours, behind any reverse proxy that terminates TLS (Traefik, Caddy, nginx and
the like), at a real `https://` address that phones and other computers can open. It is the same copy as `npm run local`
(`docs/self-host.md`), with two things added: the address people open, and listening on every interface. Nothing here deploys to
Cloudflare; `wrangler.jsonc`, `npm run deploy` and `wrangler deploy` are untouched and stay the main site's. Never run them from this fork.

The examples below use the placeholder hostname `lexicommons.example.com` and the placeholder state folder `/path/to/lexicommons-state`.
Use your own. Passkeys are made for the hostname, so changing it later means everyone makes a new passkey (their accounts and progress stay).

## How it works

- `Dockerfile` builds `node:24-bookworm-slim` with the repo and its dependencies (`npm ci`, using `.npmrc`'s `legacy-peer-deps`), plus
  `ca-certificates` (workerd won't start without them).
- Its command is `node scripts/local.mjs --port 8787`, the same path as `npm run local`. On every start it applies the D1 migrations, merges
  this repo's library into the copy's (a pack the copy's admin changed stays theirs), then runs `wrangler dev` with Miniflare/workerd
  storing everything locally.
- Two environment variables make it a served copy (`scripts/local.mjs servedAt`):
  - `LEXICOMMONS_ORIGIN=https://<your hostname>`: becomes `PUBLIC_ORIGIN`; `RP_ID` (passkeys) is its hostname; `wrangler dev` gets
    `--local-upstream <host> --upstream-protocol https`, so the Worker sees the request as `https://<host>/…`, as the MCP endpoint and the
    OAuth metadata need (without `--upstream-protocol https` the issuer comes out as `http://`). Cookies stay `Secure`, as they must behind
    TLS. It must be `https://` with nothing after the host; anything else stops the start with a message. It must be exactly the address
    your proxy serves.
  - `LEXICOMMONS_IP=0.0.0.0` (set in the image): `wrangler dev --ip`, so the proxy can reach port 8787. Unset, `wrangler dev` listens on
    localhost only, as before.
  - Unset `LEXICOMMONS_ORIGIN`, the script behaves exactly as upstream's `npm run local`.
- The container's SIGTERM stops `wrangler dev` too, and the copy's record of its process is cleared. Run it with an init process
  (`docker run --init`, or `init: true` in compose).

## Persistent state

Everything lives in `/app/.state-local` (declared a `VOLUME`):

- `state/` – Miniflare's D1 (accounts, progress, Explore), KV (OAuth), both R2 buckets (the library and uploads), the practice room's
  Durable Objects, rate limiter state.
- `copy.json` – the copy's upload-signing key and what the library seed put in (so a rerun knows what an admin changed).

Back up that folder; losing it loses every account. With a bind mount, the folder must be writable by uid 1000 (`node` in the image):
`mkdir -p /path/to/lexicommons-state && chown 1000:1000 /path/to/lexicommons-state`.

## What's off or different on this copy

- **Sign-in is passkeys only.** Google, GitHub and Apple are off (their client ids are passed empty; Apple's need four values the copy
  doesn't have). Behind the proxy's TLS passkeys work for real, unlike on `localhost`. To add Google or GitHub later: register an OAuth app
  whose callback is exactly `https://<your hostname>/login/<google|github>/callback`, then pass `--var GOOGLE_SIGNIN_CLIENT_ID:…` /
  `GITHUB_CLIENT_ID:…` instead of the empty ones in `scripts/local.mjs`, and their client secrets through a `.dev.vars` file in `/app`
  (`GOOGLE_SIGNIN_CLIENT_SECRET=…`, `GITHUB_CLIENT_SECRET=…`; gitignored, never committed).
- **Sync across devices through Google Drive, Dropbox or OneDrive is off** (their app ids are empty). The account's own copy of progress
  (`/api/account/sync`) still works, so a phone and a computer signed in to one account share progress.
- **Account email is off** (`EMAIL_FROM` empty): no codes, no getting back in by email. Under `wrangler dev`, Cloudflare Email would only be
  simulated anyway (written to a file, never sent).
- **Reminders are off:** no VAPID keys, and `wrangler dev` never fires the cron (`/cdn-cgi/local/scheduled` would, by hand).
- **The in-app AI takes a key of your own** (`OWN_KEY_ENABLED`), as on any local copy.
- **Rate limiters** count per connection; behind a proxy that may be one key for everyone. Their limits are far above a household's use.
- The terms and privacy pages are the main site's and don't describe this copy.

## Running it

Plain Docker, with your proxy forwarding `https://lexicommons.example.com` to port 8787:

```sh
docker build -t lexicommons-selfhost .
docker run -d --init --restart unless-stopped --name lexicommons \
  -e LEXICOMMONS_ORIGIN=https://lexicommons.example.com \
  -v /path/to/lexicommons-state:/app/.state-local \
  -p 8787:8787 lexicommons-selfhost
```

The first start takes a minute or two (migrations, then about 250 library files); later starts are quicker. The log says
"Lexicommons is running: https://…/app/" once it's up.

To try it without a proxy, leave out `LEXICOMMONS_ORIGIN` and publish on `127.0.0.1:8787`: it's then a plain local copy at
`http://localhost:8787/app/`, with passkeys for `localhost`.

### One example: compose with Traefik labels

Any reverse proxy works; this is only one example, with placeholder values. `websecure` stands for whatever your Traefik's TLS entrypoint
is called, and the container must be on a network Traefik watches.

```yaml
services:
  lexicommons:
    build: /path/to/lexicommons          # a checkout of this repo
    restart: unless-stopped
    init: true
    environment:
      LEXICOMMONS_ORIGIN: https://lexicommons.example.com   # the same host as the rule below
    volumes:
      - /path/to/lexicommons-state:/app/.state-local
    labels:
      - traefik.enable=true
      - traefik.http.routers.lexicommons.rule=Host(`lexicommons.example.com`)
      - traefik.http.routers.lexicommons.entrypoints=websecure
      - traefik.http.routers.lexicommons.tls=true
      - traefik.http.services.lexicommons.loadbalancer.server.port=8787
```

### Day to day

- Make yourself an admin, after creating your account in the app:
  `docker exec -it lexicommons node scripts/local.mjs admin` (with several accounts it lists them; add `--user <id>`).
- Update: pull this repo, rebuild the image and recreate the container. Migrations and the library merge run on start; accounts stay.
- Speech models (optional, ~1 GB, Whisper on the device): mount a second volume at `/app/public/models`, then
  `docker exec -it lexicommons node scripts/local.mjs speech`. Without the mount they're lost when the container is recreated.

## Checked on 10 Dec 2026

- `npm run local` (in `node:24-bookworm`) installed, applied migrations, put 256 files in the library ("122 packs in 75 languages and
  3 books") and served on Linux; no change was needed for Linux.
- The image with `LEXICOMMONS_ORIGIN` set to a test hostname: started on a fresh volume, answered on the published port; the OAuth
  metadata's issuer and the MCP resource were `https://<that host>…`; a passkey sign-up's options named that host as `rp.id`, with a
  `Secure` cookie; `docker stop` took under a second and a restart on the same volume skipped the library upload and came up again.
- `node scripts/test-local-copy.mjs` and `node scripts/test-packs.mjs` pass.
