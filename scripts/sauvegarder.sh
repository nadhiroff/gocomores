#!/bin/sh
# Sauvegarde la base et les photos du conteneur dans sauvegardes/AAAA-MM-JJ_HHMM/
# Usage : ./scripts/sauvegarder.sh
set -e
cd "$(dirname "$0")/.."
. ./.env 2>/dev/null || true

dossier="sauvegardes/$(date +%Y-%m-%d_%H%M)"
mkdir -p "$dossier"

docker compose exec -T db mysqldump -uroot -p"${DB_ROOT_PASSWORD:-root}" \
  --single-transaction --routines gocomores > "$dossier/base.sql"
docker compose exec -T app tar -czf - -C /app uploads > "$dossier/uploads.tar.gz"

echo "Sauvegarde faite dans $dossier"
