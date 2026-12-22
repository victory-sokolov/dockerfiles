FROM haproxy:3.4

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /run/haproxy /usr/local/etc/haproxy/certs \
    && chown haproxy:haproxy /run/haproxy /usr/local/etc/haproxy/certs

COPY haproxy.cfg /usr/local/etc/haproxy/haproxy.cfg

USER haproxy

EXPOSE 80 443

# HAPROXY_STATS_PASSWORD is expanded by HAProxy from the environment.
CMD ["sh", "-c", ": \"${HAPROXY_STATS_PASSWORD:?Set HAPROXY_STATS_PASSWORD at runtime}\" && exec haproxy -f /usr/local/etc/haproxy/haproxy.cfg"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD curl -fsS -u "admin:$HAPROXY_STATS_PASSWORD" http://127.0.0.1:1936/stats >/dev/null || exit 1
