#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker compose up -d --wait postgres metabase
docker compose run --build --rm etl
docker compose exec -T postgres psql -X -v ON_ERROR_STOP=1 -U atlas_user -d atlas \
  -c 'SELECT * FROM atlas_dbt.controle;'
