#!/bin/sh
# Dumps the colima database to backups/colima-<date>.sql.gz; run from infra/ (cron-friendly)
set -eu
cd "$(dirname "$0")/.."
mkdir -p backups
file="backups/colima-$(date +%Y%m%d-%H%M%S).sql.gz"
docker compose exec -T b2b-db pg_dump -U postgres colima | gzip > "$file"
echo "$file"
# keep the last 14 dumps
ls -1t backups/colima-*.sql.gz | tail -n +15 | xargs -r rm --
