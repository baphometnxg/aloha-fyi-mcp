#!/usr/bin/env bash
# Cloud Agent start: per-boot reconciliation. Starts the PostgreSQL daemon (the
# database contents are durable in the environment snapshot; only the process
# needs (re)starting on each boot) and waits until it accepts connections.
# Returns once Postgres is ready; the MCP HTTP server runs as a terminal.
set -euo pipefail

PG_VER="$(ls /etc/postgresql/ 2>/dev/null | sort -n | tail -1)"
if [ -n "$PG_VER" ]; then
  sudo pg_ctlcluster "$PG_VER" main start 2>/dev/null || true
fi

for _ in $(seq 1 30); do
  if pg_isready -h localhost -p 5432 >/dev/null 2>&1; then
    echo "[start] PostgreSQL ready"
    exit 0
  fi
  sleep 1
done

echo "[start] WARNING: PostgreSQL did not become ready in time" >&2
exit 0
