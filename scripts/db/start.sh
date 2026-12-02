#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=env.sh
source "$SCRIPT_DIR/env.sh"

if [[ ! -x "$MYSQL_HOME/bin/mysqld" ]]; then
  echo "ERROR: MySQL is not installed. Run scripts/db/install.sh first." >&2
  exit 1
fi

if [[ -f "$PIDFILE" ]] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
  echo "MySQL already running (pid $(cat "$PIDFILE"))"
  exit 0
fi

mkdir -p "$BASE_DIR"
echo "Starting MySQL on 127.0.0.1:$MYSQL_PORT"
nohup "$MYSQL_HOME/bin/mysqld" --defaults-file="$CONF" >"$DATA_DIR/stdout.log" 2>&1 &

for _ in $(seq 1 30); do
  if "$MYSQL_HOME/bin/mysqladmin" --protocol=socket --socket="$SOCKET" -uroot ping >/dev/null 2>&1; then
    echo "MySQL is ready"
    exit 0
  fi
  sleep 1
done

echo "ERROR: MySQL did not become ready. Check $ERROR_LOG" >&2
tail -n 30 "$ERROR_LOG" >&2 || true
exit 1
