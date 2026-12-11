# A copy of Lexicommons served from a container (docs/self-host-server.md): scripts/local.mjs, the same path as `npm run local`,
# with its state on a volume and the address people open given as LEXICOMMONS_ORIGIN. Nothing here deploys anywhere.
FROM node:24-bookworm-slim

ENV NODE_ENV=development \
    WRANGLER_SEND_METRICS=false \
    LEXICOMMONS_IP=0.0.0.0

# workerd (wrangler dev's runtime) won't start without the system's CA certificates; the slim image has none.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN chown node:node /app
USER node

COPY --chown=node:node package.json package-lock.json .npmrc ./
RUN npm ci --no-audit --no-fund --loglevel=error && npm cache clean --force

COPY --chown=node:node . .
# The copy's database, KV, buckets, Durable Objects and its own record (copy.json) all live here: mount a volume on it.
RUN mkdir -p /app/.state-local
VOLUME /app/.state-local

EXPOSE 8787
# On every start: migrations, then this repo's library merged in (a copy's admin changes kept), then wrangler dev on 0.0.0.0:8787.
CMD ["node", "scripts/local.mjs", "--port", "8787"]
