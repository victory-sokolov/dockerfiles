#!/bin/sh
set -eu

# Run once at startup, then daily at 02:00 UTC.
while true; do
    /usr/local/bin/backup.sh

    now="$(date -u +%s)"
    day_start=$(( now / 86400 * 86400 ))
    next_run=$(( day_start + 7200 ))
    if [ "$next_run" -le "$now" ]; then
        next_run=$(( next_run + 86400 ))
    fi
    sleep $(( next_run - now ))
done
