#!/bin/sh
set -eu

: "${POSTGRES_HOST:?POSTGRES_HOST is required}"
: "${POSTGRES_DB:?POSTGRES_DB is required}"
: "${POSTGRES_USER:?POSTGRES_USER is required}"
: "${PGPASSWORD:?PGPASSWORD is required}"
: "${R2_BUCKET:?R2_BUCKET is required}"
: "${R2_ENDPOINT:?R2_ENDPOINT is required}"
: "${AWS_ACCESS_KEY_ID:?AWS_ACCESS_KEY_ID is required}"
: "${AWS_SECRET_ACCESS_KEY:?AWS_SECRET_ACCESS_KEY is required}"

export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-auto}"

timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
filename="${POSTGRES_DB}-${timestamp}.sql.gz"
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
dump_file="${workdir}/${POSTGRES_DB}-${timestamp}.sql"
backup_file="${workdir}/${filename}"

pg_dump \
    --host="$POSTGRES_HOST" \
    --username="$POSTGRES_USER" \
    --dbname="$POSTGRES_DB" \
    --no-owner \
    --no-privileges \
    > "$dump_file"

gzip -9 -c "$dump_file" > "$backup_file"
rm -f "$dump_file"

aws --endpoint-url "$R2_ENDPOINT" s3 cp \
    "$backup_file" "s3://${R2_BUCKET}/backups/${filename}" \
    --only-show-errors

retention_days="${BACKUP_RETENTION_DAYS:-30}"
if [ "$retention_days" -gt 0 ]; then
    cutoff_epoch=$(( $(date -u +%s) - retention_days * 86400 ))
    cutoff="$(date -u -d "@${cutoff_epoch}" +%Y-%m-%dT%H:%M:%S.000Z)"
    old_keys="$(aws --endpoint-url "$R2_ENDPOINT" s3api list-objects-v2 \
        --bucket "$R2_BUCKET" \
        --prefix "backups/" \
        --query "Contents[?LastModified<'${cutoff}'].Key" \
        --output text 2>/dev/null || true)"

    for key in $old_keys; do
        [ "$key" = "None" ] && continue
        aws --endpoint-url "$R2_ENDPOINT" s3 rm \
            "s3://${R2_BUCKET}/${key}" \
            --only-show-errors
    done
fi

echo "Backup uploaded: s3://${R2_BUCKET}/backups/${filename}"
