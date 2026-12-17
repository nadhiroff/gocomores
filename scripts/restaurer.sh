#!/bin/sh
# Restaure une sauvegarde dans les conteneurs (remplace les données actuelles).
# Usage : ./scripts/restaurer.sh sauvegardes/2026-12-10_1430
#    ou : ./scripts/restaurer.sh mon-export.sql      (base seule)
set -e
cd "$(dirname "$0")/.."
. ./.env 2>/dev/null || true

src="$1"
[ -n "$src" ] || { echo "Usage : $0 <dossier de sauvegarde | fichier .sql>"; exit 1; }

if [ -d "$src" ]; then sql="$src/base.sql"; else sql="$src"; fi

docker compose exec -T db mysql -uroot -p"${DB_ROOT_PASSWORD:-root}" gocomores < "$sql"
echo "Base restaurée depuis $sql"

if [ -d "$src" ] && [ -f "$src/uploads.tar.gz" ]; then
  docker compose exec -T app tar -xzf - -C /app < "$src/uploads.tar.gz"
  echo "Photos restaurées"
fi
