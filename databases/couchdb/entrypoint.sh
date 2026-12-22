#!/bin/bash
set -euo pipefail

: "${COUCHDB_USER:?COUCHDB_USER is required}"
: "${COUCHDB_PASSWORD:?COUCHDB_PASSWORD is required}"

# Start CouchDB in background
/docker-entrypoint.sh couchdb &
couchdb_pid=$!

trap 'kill -TERM "$couchdb_pid" 2>/dev/null || true' TERM INT

# Wait for CouchDB to be ready
ready=false
for _ in $(seq 1 60); do
  if curl -fsS http://localhost:5984/_up | grep -q '"status":"ok"'; then
    ready=true
    break
  fi
  echo "Waiting for CouchDB to be ready..."
  sleep 2
done

if [ "$ready" != true ]; then
  echo "CouchDB did not become ready in time" >&2
  exit 1
fi

echo "CouchDB is ready, initializing system databases..."

# The same system databases may already exist on restart; ignore HTTP 412.
for db in _users _replicator _global_changes; do
  curl -fsS -u "$COUCHDB_USER:$COUCHDB_PASSWORD" -X PUT "http://localhost:5984/$db" >/dev/null || true
done

# Wait for CouchDB to finish (keep foreground process alive)
wait "$couchdb_pid"
