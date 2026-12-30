# syntax=docker/dockerfile:1
# check=skip=SecretsUsedInArgOrEnv

ARG NODE_VERSION=24
ARG BUN_VERSION=1.4.5

FROM oven/bun:${BUN_VERSION} AS bun
FROM node:${NODE_VERSION}-bookworm-slim AS base

COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun

WORKDIR /app

# Normalize single-package and pruned workspace build contexts.
FROM base AS source
ARG PREVIEW_WORKSPACES=""
COPY . .
RUN set -e; mkdir -p /preview/manifests /preview/source \
    && if [ -n "$PREVIEW_WORKSPACES" ]; then \
        set -f; set -- $PREVIEW_WORKSPACES; \
        for workspace do case "$workspace" in -*) exit 1 ;; esac; done; \
        bun x turbo prune "$@" --docker; \
        cp -a out/json/. /preview/manifests/; \
        cp out/bun.lock /preview/manifests/bun.lock; \
        cp -a out/full/. /preview/source/; \
        if [ -f .env.local ]; then cp .env.local /preview/source/; fi; \
    else \
        cp package.json bun.lock /preview/manifests/; \
        cp -a . /preview/source/; \
    fi

FROM base AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 make g++ ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=source /preview/manifests/ ./

RUN --mount=type=cache,id=fly-preview-bun,target=/root/.bun/install/cache,sharing=locked \
    CI=true LEFTHOOK=0 bun install --frozen-lockfile

COPY --from=source /preview/source/ ./

ENV NODE_ENV=production

ARG PREVIEW_ORIGIN
ARG BUILD_SCRIPT=build
ARG DOTENV_BUILD_CACHE_KEY=none
ARG PREVIEW_CACHE_SCOPE=local
ARG NEXT_CACHE_DIR=/app/.next/cache
RUN --mount=type=cache,id=fly-preview-next-${PREVIEW_CACHE_SCOPE},target=${NEXT_CACHE_DIR},sharing=locked \
    --mount=type=secret,id=DOTENV_PRIVATE_KEY_LOCAL,env=DOTENV_PRIVATE_KEY_LOCAL \
    --mount=type=secret,id=DATABASE_URL,env=DATABASE_URL \
    if [ -n "$PREVIEW_ORIGIN" ]; then \
        export BETTER_AUTH_URL="$PREVIEW_ORIGIN" NEXT_PUBLIC_BETTER_AUTH_URL="$PREVIEW_ORIGIN" NEXT_PUBLIC_APP_URL="$PREVIEW_ORIGIN"; \
    fi; \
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
