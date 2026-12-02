#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=env.sh
source "$SCRIPT_DIR/env.sh"

if [[ -x "$MYSQL_HOME/bin/mysqladmin" ]] && "$MYSQL_HOME/bin/mysqladmin" --protocol=socket --socket="$SOCKET" -uroot ping >/dev/null 2>&1; then
  "$MYSQL_HOME/bin/mysqladmin" --protocol=socket --socket="$SOCKET" -uroot shutdown
  echo "MySQL stopped"
  exit 0
fi

if [[ -f "$PIDFILE" ]]; then
  PID="$(cat "$PIDFILE")"
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID"
    echo "Sent TERM to MySQL pid $PID"
    exit 0
  fi
fi

echo "MySQL is not running"
