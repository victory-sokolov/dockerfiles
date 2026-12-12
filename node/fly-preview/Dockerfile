# syntax=docker/dockerfile:1
ARG NODE_VERSION=24
FROM oven/bun:1 AS bun
FROM node:${NODE_VERSION}-bookworm-slim AS build
COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends python3 make g++ ca-certificates && rm -rf /var/lib/apt/lists/*
# Copy workspace manifests and sources to support workspace installs and lifecycle scripts.
# A .dockerignore excluding local dependencies and credentials is required.
COPY . .
ARG PACKAGE_MANAGER=auto
ARG BUILD_SCRIPT=build
RUN set -eu; \
    manager="$PACKAGE_MANAGER"; \
    if [ "$manager" = auto ]; then \
      if [ -f bun.lock ] || [ -f bun.lockb ]; then manager=bun; \
      elif [ -f package-lock.json ]; then manager=npm; \
      elif [ -f pnpm-lock.yaml ]; then manager=pnpm; \
      else echo "No supported lockfile"; exit 1; fi; \
    fi; \
    case "$manager" in \
      bun) bun install --frozen-lockfile ;; \
      npm) npm ci ;; \
      pnpm) npm install -g corepack && corepack enable && pnpm install --frozen-lockfile ;; \
      *) echo "Unsupported package manager"; exit 1 ;; \
    esac; \
    if [ -n "$BUILD_SCRIPT" ]; then "$manager" run "$BUILD_SCRIPT"; fi; \
    printf '%s' "$manager" > /app/.preview-package-manager
FROM node:${NODE_VERSION}-bookworm-slim AS runtime
COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun
RUN npm install -g corepack && corepack enable
WORKDIR /app
ENV NODE_ENV=production HOSTNAME=0.0.0.0 HOST=0.0.0.0 PORT=3000
ARG START_SCRIPT=start
ENV START_SCRIPT=${START_SCRIPT}
COPY --from=build --chown=node:node /app /app
USER node
EXPOSE 3000
CMD ["sh", "-c", "exec \"$(cat /app/.preview-package-manager)\" run \"$START_SCRIPT\""]
