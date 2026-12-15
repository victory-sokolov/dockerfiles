#!/usr/bin/env bash

set -euo pipefail
umask 077

if [[ "$#" != 1 || ! "$1" =~ ^[0-9]{1,20}$ ]]; then
    echo "Expected numeric repository ID" >&2
    exit 1
fi

name="preview_$1"

# Serialize provisioning across all repositories on the single database machine.
mkdir -p "$PGDATA/preview-credentials"
chmod 0700 "$PGDATA/preview-credentials"

exec 9>"$PGDATA/preview-credentials/.lock"
flock -x 9

file="$PGDATA/preview-credentials/$name"

if [[ ! -s "$file" ]]; then
    od -An -N32 -tx1 /dev/urandom |
        tr -d ' \n' > "$file.tmp"

    mv "$file.tmp" "$file"
fi

password=$(cat "$file")
[[ "$password" =~ ^[a-f0-9]{64}$ ]]

# Run through the local Unix socket as the PostgreSQL OS user.
# SQL inputs are constrained above; no credential is passed in process arguments.
su-exec postgres psql -X -q -v ON_ERROR_STOP=1 -d postgres >/dev/null <<SQL
REVOKE CONNECT ON DATABASE postgres FROM PUBLIC;
REVOKE CONNECT ON DATABASE template1 FROM PUBLIC;

SELECT format(
    'CREATE ROLE %I LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION PASSWORD %L',
    '$name',
    '$password'
)
WHERE NOT EXISTS (
    SELECT FROM pg_roles WHERE rolname = '$name'
) \gexec

SELECT format(
    'CREATE DATABASE %I OWNER %I',
    '$name',
    '$name'
)
WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = '$name'
) \gexec

REVOKE ALL ON DATABASE "$name" FROM PUBLIC;
GRANT CONNECT ON DATABASE "$name" TO "$name";
SQL

printf 'PREVIEW_DB_PASSWORD=%s\n' "$password"
