#!/usr/bin/env bash
# Cloud Agent install: idempotent repository bootstrap for the aloha.fyi MCP server.
#   - installs PostgreSQL (system dependency) if missing
#   - installs npm dependencies and compiles TypeScript
#   - creates the local dev database + schema + seed data
#   - generates the sample events JSON the events tool reads
# Safe to re-run.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# ── System dependency: PostgreSQL ──
if ! command -v pg_ctlcluster >/dev/null 2>&1; then
  echo "[install] installing PostgreSQL..."
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postgresql postgresql-contrib
else
  echo "[install] PostgreSQL already installed"
fi

PG_VER="$(ls /etc/postgresql/ 2>/dev/null | sort -n | tail -1)"

# ── Node dependencies + build ──
echo "[install] installing npm dependencies..."
npm ci
echo "[install] building TypeScript..."
npm run build

# ── Start PostgreSQL so we can load schema + seed ──
if [ -n "$PG_VER" ]; then
  sudo pg_ctlcluster "$PG_VER" main start 2>/dev/null || true
fi
for _ in $(seq 1 30); do
  if pg_isready -h localhost -p 5432 >/dev/null 2>&1; then break; fi
  sleep 1
done

# ── Database schema + seed (idempotent) ──
bash "$REPO_ROOT/.cursor/setup-db.sh"

# ── Sample events file for search_hawaii_events ──
node "$REPO_ROOT/.cursor/make-events.js"

echo "[install] done."
