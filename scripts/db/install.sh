#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=env.sh
source "$SCRIPT_DIR/env.sh"

ARCHIVE_DIR="${ORBIT_BOOTSTRAP_DIR:-/tmp/orbit-bootstrap}"
ARCHIVE="$ARCHIVE_DIR/$MYSQL_DIST.tar.gz"
DOWNLOAD_URL="https://dev.mysql.com/get/Downloads/MySQL-8.4/$MYSQL_DIST.tar.gz"

mkdir -p "$HOME/.local/opt" "$HOME/.local/var" "$ARCHIVE_DIR"

if [[ -x "$MYSQL_HOME/bin/mysqld" ]]; then
  echo "MySQL already installed at $MYSQL_HOME"
else
  if [[ ! -f "$ARCHIVE" ]]; then
    echo "Downloading $DOWNLOAD_URL"
    curl -fsSL --retry 3 --retry-delay 2 -o "$ARCHIVE" "$DOWNLOAD_URL"
  fi

  echo "SHA256 (record this in evidence):"
  shasum -a 256 "$ARCHIVE" | tee "$ARCHIVE_DIR/mysql-sha256.txt"

  echo "Extracting to $HOME/.local/opt"
  tar -xzf "$ARCHIVE" -C "$HOME/.local/opt"

  EXTRACTED="$(find "$HOME/.local/opt" -maxdepth 1 -type d -name "mysql-${MYSQL_VERSION}-macos*" | head -n 1)"
  if [[ -z "$EXTRACTED" ]]; then
    echo "ERROR: extracted MySQL directory not found under $HOME/.local/opt" >&2
    exit 1
  fi
  if [[ -n "$MYSQL_HOME" && "$MYSQL_HOME" == "$HOME/.local/opt/mysql-"* ]]; then
    rm -rf "$MYSQL_HOME"
  fi
  mv "$EXTRACTED" "$MYSQL_HOME"

  xattr -dr com.apple.quarantine "$MYSQL_HOME" 2>/dev/null || true
fi

ln -sfn "$MYSQL_HOME" "$MYSQL_LINK"

mkdir -p "$BASE_DIR" "$DATA_DIR"

if [[ -n "$(ls -A "$DATA_DIR" 2>/dev/null)" && ! -d "$DATA_DIR/mysql" ]]; then
  echo "ERROR: $DATA_DIR is not empty but is not an initialized MySQL data directory." >&2
  echo "Move it aside, then rerun this script." >&2
  exit 1
fi

if [[ ! -f "$CONF" ]]; then
  cat > "$CONF" <<EOF
[mysqld]
basedir=$MYSQL_HOME
datadir=$DATA_DIR
port=$MYSQL_PORT
socket=$SOCKET
pid-file=$PIDFILE
log-error=$ERROR_LOG
bind-address=127.0.0.1
mysqlx=0
character-set-server=utf8mb4
collation-server=utf8mb4_0900_ai_ci

[client]
socket=$SOCKET
EOF
fi

if [[ ! -d "$DATA_DIR/mysql" ]]; then
  echo "Initializing MySQL data directory"
  "$MYSQL_HOME/bin/mysqld" --defaults-file="$CONF" --initialize-insecure
fi

"$SCRIPT_DIR/start.sh"

echo "Creating databases and development user"
"$MYSQL_HOME/bin/mysql" --protocol=socket --socket="$SOCKET" -uroot <<SQL
CREATE DATABASE IF NOT EXISTS \`$ORBIT_DB\`
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS \`$ORBIT_TEST_DB\`
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER IF NOT EXISTS '$ORBIT_DB_USER'@'localhost' IDENTIFIED BY '$ORBIT_DB_PASSWORD';
CREATE USER IF NOT EXISTS '$ORBIT_DB_USER'@'127.0.0.1' IDENTIFIED BY '$ORBIT_DB_PASSWORD';
GRANT ALL PRIVILEGES ON \`$ORBIT_DB\`.* TO '$ORBIT_DB_USER'@'localhost';
GRANT ALL PRIVILEGES ON \`$ORBIT_DB\`.* TO '$ORBIT_DB_USER'@'127.0.0.1';
GRANT ALL PRIVILEGES ON \`$ORBIT_TEST_DB\`.* TO '$ORBIT_DB_USER'@'localhost';
GRANT ALL PRIVILEGES ON \`$ORBIT_TEST_DB\`.* TO '$ORBIT_DB_USER'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

"$SCRIPT_DIR/status.sh"
