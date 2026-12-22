FROM python:3.14-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

RUN useradd --create-home --shell /bin/bash app

WORKDIR /app
RUN chown app:app /app

RUN pip install --no-cache-dir uv

COPY requirements.txt ./
RUN uv venv /opt/venv && \
    uv pip install --python /opt/venv/bin/python --no-cache -r requirements.txt
ENV PATH="/opt/venv/bin:$PATH"

COPY --chown=app:app ./celery_main ./celery_main

USER app

ENTRYPOINT ["celery", "-A", "celery_main", "worker", "--concurrency=5", "--loglevel=info"]
