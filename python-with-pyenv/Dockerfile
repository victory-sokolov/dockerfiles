FROM ubuntu:24.04

ARG PYTHON_VERSION=3.14.11
ARG PYENV_VERSION=v2.9.1

ENV DEBIAN_FRONTEND=noninteractive \
    PYENV_ROOT=/opt/pyenv \
    PATH=/opt/pyenv/shims:/opt/pyenv/bin:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    libssl-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    libncurses-dev \
    xz-utils \
    tk-dev \
    libffi-dev \
    liblzma-dev \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash app

RUN git clone --depth 1 --branch "${PYENV_VERSION}" https://github.com/pyenv/pyenv.git "$PYENV_ROOT" \
    && pyenv install "$PYTHON_VERSION" \
    && pyenv global "$PYTHON_VERSION" \
    && pyenv rehash \
    && chown -R app:app "$PYENV_ROOT"

ENV HOME=/home/app

USER app
WORKDIR /home/app

CMD ["bash"]
