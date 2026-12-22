FROM debian:13-slim

ENV PGBOUNCER_HOME=/etc/pgbouncer

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    pgbouncer \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Create pgbouncer user (if the package did not already) and config directory
RUN (id -u pgbouncer >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin pgbouncer) \
    && mkdir -p ${PGBOUNCER_HOME} \
    && chown -R pgbouncer:pgbouncer ${PGBOUNCER_HOME}

# Copy default config files (mount your own secrets at runtime in production)
COPY --chown=pgbouncer:pgbouncer pgbouncer.ini userlist.txt ${PGBOUNCER_HOME}/
RUN chmod 0600 ${PGBOUNCER_HOME}/pgbouncer.ini ${PGBOUNCER_HOME}/userlist.txt

# Expose default PgBouncer port
EXPOSE 6432

# Run as non-root
USER pgbouncer

ENTRYPOINT ["pgbouncer"]
CMD ["-u", "pgbouncer", "/etc/pgbouncer/pgbouncer.ini"]
