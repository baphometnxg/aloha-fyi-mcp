#!/usr/bin/env bash
# Idempotent local PostgreSQL setup for the aloha.fyi MCP dev environment.
# Creates the `aloha` role + database and loads .cursor/schema.sql (schema + seed).
# Safe to re-run: role/db creation is guarded and the schema seed truncates+reloads.
set -euo pipefail

DB_NAME="${ALOHA_DB_NAME:-aloha}"
DB_USER="${ALOHA_DB_USER:-aloha}"
DB_PASS="${ALOHA_DB_PASS:-aloha}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

run_su() { sudo -u postgres psql -v ON_ERROR_STOP=1 "$@"; }

# Role
if [ -z "$(run_su -tAc "SELECT 1 FROM pg_roles WHERE rolname='${DB_USER}'")" ]; then
  run_su -c "CREATE ROLE ${DB_USER} LOGIN PASSWORD '${DB_PASS}' SUPERUSER;"
  echo "[setup-db] created role ${DB_USER}"
else
  run_su -c "ALTER ROLE ${DB_USER} LOGIN PASSWORD '${DB_PASS}' SUPERUSER;"
  echo "[setup-db] role ${DB_USER} already exists (password ensured)"
fi

# Database
if [ -z "$(run_su -tAc "SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'")" ]; then
  run_su -c "CREATE DATABASE ${DB_NAME} OWNER ${DB_USER};"
  echo "[setup-db] created database ${DB_NAME}"
else
  echo "[setup-db] database ${DB_NAME} already exists"
fi

# Schema + seed (idempotent — schema.sql truncates and reloads seed rows)
sudo -u postgres psql -v ON_ERROR_STOP=1 -d "${DB_NAME}" -f "${SCRIPT_DIR}/schema.sql"
echo "[setup-db] schema + seed loaded into ${DB_NAME}"
