#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JAR="$(find "$ROOT/apps/server/target" -maxdepth 1 -type f -name 'orbit-server-*.jar' ! -name '*.original' | sort | tail -n 1 || true)"
PORT="${ORBIT_HEALTH_PORT:-18080}"
LOG="${TMPDIR:-/tmp}/orbit-backend-health.log"

if [ -z "$JAR" ] || [ ! -f "$JAR" ]; then
  echo "ERROR: packaged orbit-server JAR not found under $ROOT/apps/server/target; run make backend-verify first" >&2
  exit 1
fi

SERVER_PORT="$PORT" java -jar "$JAR" >"$LOG" 2>&1 &
PID=$!

cleanup() {
  kill "$PID" 2>/dev/null || true
  wait "$PID" 2>/dev/null || true
}
trap cleanup EXIT

OK=0
for _ in $(seq 1 40); do
  if curl -sf "http://127.0.0.1:$PORT/actuator/health" >"$LOG.health" 2>/dev/null; then
    OK=1
    break
  fi
  if ! kill -0 "$PID" 2>/dev/null; then
    break
  fi
  sleep 1
done

echo "port=$PORT pid=$PID"
echo "--- health response ---"
cat "$LOG.health" 2>/dev/null || true
echo
echo "--- app log tail ---"
tail -n 20 "$LOG" 2>/dev/null || true

if [ "$OK" -ne 1 ]; then
  echo "health check failed"
  exit 1
fi

echo "health check passed"
