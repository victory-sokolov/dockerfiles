FROM couchdb:3.5

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && rm -rf /var/lib/apt/lists/*

COPY --chown=couchdb:couchdb ./entrypoint.sh /entrypoint.sh
RUN chmod 0755 /entrypoint.sh

# The image defaults to root; run as the unprivileged couchdb user.
USER couchdb

ENTRYPOINT ["/entrypoint.sh"]
