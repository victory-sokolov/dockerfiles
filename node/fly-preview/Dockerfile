# syntax=docker/dockerfile:1

ARG NODE_VERSION=24

FROM oven/bun:latest AS bun
FROM node:${NODE_VERSION}-bookworm-slim AS base

COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun

WORKDIR /app

FROM base AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 make g++ ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY . .

# Git hooks are unnecessary in containers. Remove only an explicit standalone
# Lefthook prepare command from the build copy, preserving other lifecycle scripts.
RUN node -e 'const fs = require("node:fs"); const file = "package.json"; const pkg = JSON.parse(fs.readFileSync(file, "utf8")); if (pkg.scripts?.prepare?.trim() === "lefthook install") { delete pkg.scripts.prepare; fs.writeFileSync(file, JSON.stringify(pkg, null, 2) + "\\n"); }' \
    && LEFTHOOK=0 bun install --frozen-lockfile

ARG BUILD_SCRIPT=build
ARG DOTENV_BUILD_CACHE_KEY=none
RUN --mount=type=secret,id=DOTENV_PRIVATE_KEY_LOCAL,env=DOTENV_PRIVATE_KEY_LOCAL \
    if [ -n "$BUILD_SCRIPT" ]; then bun run "$BUILD_SCRIPT"; fi

FROM base AS runner

ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0
ENV HOST=0.0.0.0
ENV PORT=3000

ARG START_SCRIPT=start
ENV START_SCRIPT=${START_SCRIPT}

COPY --from=builder --chown=node:node /app /app

USER node

EXPOSE 3000

CMD ["sh", "-c", "exec bun run \"$START_SCRIPT\""]
