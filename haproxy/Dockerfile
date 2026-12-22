FROM haproxy:3.4

# Ensure the 'haproxy' user is already present
USER root
RUN id -u haproxy >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin haproxy

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY --chmod=0644 haproxy.cfg /usr/local/etc/haproxy/haproxy.cfg

# Switch back to haproxy runtime user
USER haproxy

EXPOSE 80 443

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD haproxy -c -f /usr/local/etc/haproxy/haproxy.cfg || exit 1
