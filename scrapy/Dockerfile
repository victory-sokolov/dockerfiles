FROM python:3.14-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONPATH=/app \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:$PATH"

RUN useradd --create-home --shell /bin/bash app

COPY --from=ghcr.io/astral-sh/uv:0.13.15 /uv /uvx /bin/

WORKDIR /app
RUN chown app:app /app

COPY --chown=app:app pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-dev --no-install-project

COPY --chown=app:app ./celery_main ./celery_main
COPY --chown=app:app ./proxy.py ./user_agents.py ./

USER app

ENTRYPOINT ["celery", "-A", "celery_main", "worker", "--concurrency=5", "--loglevel=info"]
