#!/usr/bin/env bash
# Builds the app twice and calls /spawn on the standalone server each time:
#   KEY_COUNT=500  -> config env var is about 20 KB  -> child process runs
#   KEY_COUNT=6000 -> config env var is about 170 KB -> spawn fails with E2BIG
set -euo pipefail

PORT="${PORT:-3123}"
export NEXT_TELEMETRY_DISABLED=1

try_size() {
  local keys="$1"
  echo "== KEY_COUNT=$keys"
  rm -rf .next
  KEY_COUNT="$keys" npx next build > build.log 2>&1 || { tail -20 build.log; exit 1; }
  HOSTNAME=127.0.0.1 PORT="$PORT" node .next/standalone/server.js > server.log 2>&1 &
  local pid=$!
  for _ in $(seq 1 30); do
    curl -fs "http://127.0.0.1:$PORT/" > /dev/null 2>&1 && break
    sleep 0.5
  done
  curl -s "http://127.0.0.1:$PORT/spawn"
  echo
  kill "$pid" 2> /dev/null || true
  wait "$pid" 2> /dev/null || true
}

echo "Linux limits: ARG_MAX=$(getconf ARG_MAX) bytes total, 131072 bytes (128 KiB) per string"
try_size 500
try_size 6000
