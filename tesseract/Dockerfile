FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    TESSERACT=/usr/share/tesseract-ocr \
    TESSDATA_PREFIX=/usr/share/tesseract/tessdata

ARG TESSERACT_VERSION=5.5.6

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    autoconf \
    automake \
    libtool \
    pkg-config \
    libpng-dev \
    tesseract-ocr \
    tesseract-ocr-eng \
    libpango1.0-dev \
    libicu-dev \
    libcairo2-dev \
    libjpeg-dev \
    zlib1g-dev \
    libtiff-dev \
    ca-certificates \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR "$TESSERACT"

RUN git clone --depth 1 --branch "${TESSERACT_VERSION}" https://github.com/tesseract-ocr/tesseract \
    && git clone --depth 1 https://github.com/tesseract-ocr/langdata_lstm

WORKDIR "$TESSERACT/tesseract"

# Compile Tesseract
RUN ./autogen.sh \
    && ./configure \
    && make -j"$(nproc)" \
    && make install \
    && ldconfig \
    && make training \
    && make training-install
