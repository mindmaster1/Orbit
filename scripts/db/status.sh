#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=env.sh
source "$SCRIPT_DIR/env.sh"

if [[ ! -x "$MYSQL_HOME/bin/mysqladmin" ]]; then
  echo "MySQL is not installed"
  exit 1
fi

if ! "$MYSQL_HOME/bin/mysqladmin" --protocol=socket --socket="$SOCKET" -uroot ping 2>/dev/null; then
  echo "MySQL is not running"
  exit 1
fi

"$MYSQL_HOME/bin/mysql" --protocol=socket --socket="$SOCKET" -uroot -e "SELECT VERSION() AS version; SHOW DATABASES LIKE '$ORBIT_DB%';"
