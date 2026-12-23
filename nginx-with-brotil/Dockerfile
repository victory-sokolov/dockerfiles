ARG NGINX_VERSION=1.30.9

FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

ARG NGINX_VERSION
ARG NGX_BROTLI_COMMIT=53e0fb55f250f48fe80c0ddbf6c0f7103cdbaae1

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libpcre3-dev zlib1g-dev libssl-dev libbrotli-dev \
    wget git gcc make \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN wget -q "https://nginx.org/download/nginx-${NGINX_VERSION}.tar.gz" \
    && tar -zxf "nginx-${NGINX_VERSION}.tar.gz"
RUN git clone https://github.com/google/ngx_brotli \
    && cd ngx_brotli \
    && git checkout --detach "${NGX_BROTLI_COMMIT}" \
    && git submodule update --init --recursive --depth 1
RUN cd "nginx-${NGINX_VERSION}" \
    && ./configure --with-compat --add-dynamic-module=../ngx_brotli \
    && make -j"$(nproc)" modules

FROM nginx:${NGINX_VERSION}

ARG NGINX_VERSION

COPY --from=builder "/app/nginx-${NGINX_VERSION}/objs/ngx_http_brotli_static_module.so" /etc/nginx/modules/
COPY --from=builder "/app/nginx-${NGINX_VERSION}/objs/ngx_http_brotli_filter_module.so" /etc/nginx/modules/
RUN rm /etc/nginx/conf.d/default.conf \
    && sed -i '1i load_module modules/ngx_http_brotli_static_module.so;' /etc/nginx/nginx.conf \
    && sed -i '1i load_module modules/ngx_http_brotli_filter_module.so;' /etc/nginx/nginx.conf

COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 443
