# syntax=docker/dockerfile:1
# check=skip=SecretsUsedInArgOrEnv

ARG NODE_VERSION=24

FROM oven/bun:1.4.5 AS bun
FROM node:${NODE_VERSION}-bookworm-slim AS base

COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun

WORKDIR /app

FROM base AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 make g++ ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY package.json bun.lock ./

RUN --mount=type=cache,id=fly-preview-bun,target=/root/.bun/install/cache,sharing=locked \
    CI=true LEFTHOOK=0 bun install --frozen-lockfile

COPY . .

ENV NODE_ENV=production

ARG PREVIEW_ORIGIN
ARG BUILD_SCRIPT=build
ARG DOTENV_BUILD_CACHE_KEY=none
ARG PREVIEW_CACHE_SCOPE=local
RUN --mount=type=cache,id=fly-preview-next-${PREVIEW_CACHE_SCOPE},target=/app/.next/cache,sharing=locked \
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
