#!/usr/bin/env bash
# Loads the data, runs the checks and saves the results. Needs PostgreSQL and a database called "rules".
set -euo pipefail
cd "$(dirname "$0")"
PSQL=(psql -X -q -d "${PGDATABASE:-rules}" -v ON_ERROR_STOP=1)
"${PSQL[@]}" -f sql/01_load.sql
"${PSQL[@]}" -f sql/02_checks.sql   | tee results/checks.txt
"${PSQL[@]}" -f sql/03_analysis.sql | tee results/analysis.txt
