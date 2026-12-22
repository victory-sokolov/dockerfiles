FROM composer:2.11.4 AS composer

FROM php:8.5-fpm

ARG TIMEZONE=UTC
ARG PHP_XDEBUG_MODE=off
ARG PHP_XDEBUG_CLIENT_PORT=5902
ARG PHP_XDEBUG_CLIENT_HOST=host.docker.internal

ENV DEBIAN_FRONTEND=noninteractive

COPY --from=composer /usr/bin/composer /usr/local/bin/composer

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    tzdata \
    && docker-php-ext-install -j"$(nproc)" pdo_pgsql \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Set timezone
RUN ln -snf "/usr/share/zoneinfo/${TIMEZONE}" /etc/localtime \
    && echo "${TIMEZONE}" > /etc/timezone \
    && printf '[PHP]\ndate.timezone = "%s"\n' "${TIMEZONE}" > /usr/local/etc/php/conf.d/tzone.ini

# Install Xdebug only when enabled
RUN if [ "${PHP_XDEBUG_MODE}" != "off" ]; then \
        apt-get update \
        && apt-get install -y --no-install-recommends $PHPIZE_DEPS \
        && pecl install xdebug \
        && docker-php-ext-enable xdebug \
        && apt-get clean && rm -rf /var/lib/apt/lists/* \
        && printf 'xdebug.mode=%s\nxdebug.client_port=%s\nxdebug.client_host=%s\n' \
            "${PHP_XDEBUG_MODE}" "${PHP_XDEBUG_CLIENT_PORT}" "${PHP_XDEBUG_CLIENT_HOST}" \
            > /usr/local/etc/php/conf.d/xdebug.ini; \
    fi

COPY php.ini /usr/local/etc/php/conf.d/99-custom.ini
COPY php-fpm.conf /usr/local/etc/php-fpm.d/zz-symfony.conf
RUN rm -f /usr/local/etc/php-fpm.d/www.conf \
    /usr/local/etc/php-fpm.d/www.conf.default \
    /usr/local/etc/php-fpm.d/docker.conf \
    /usr/local/etc/php-fpm.d/zz-docker.conf

WORKDIR /var/www/symfony

EXPOSE 9000

CMD ["php-fpm", "-F"]
