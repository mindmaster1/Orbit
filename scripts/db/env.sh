#!/usr/bin/env bash
# Shared local MySQL settings. Safe to source.

MYSQL_VERSION="${MYSQL_VERSION:-8.4.13.1}"
MYSQL_DIST="mysql-${MYSQL_VERSION}-macos15-arm64"
MYSQL_HOME="${MYSQL_HOME:-$HOME/.local/opt/mysql-${MYSQL_VERSION}}"
MYSQL_LINK="${MYSQL_LINK:-$HOME/.local/opt/mysql}"
BASE_DIR="${ORBIT_MYSQL_BASE_DIR:-$HOME/.local/var/mysql-orbit}"
DATA_DIR="$BASE_DIR/data"
CONF="$BASE_DIR/my.cnf"
SOCKET="$BASE_DIR/mysql.sock"
PIDFILE="$BASE_DIR/mysql.pid"
ERROR_LOG="$BASE_DIR/error.log"
MYSQL_PORT="${ORBIT_MYSQL_PORT:-3306}"
ORBIT_DB="${ORBIT_DB:-orbit}"
ORBIT_TEST_DB="${ORBIT_TEST_DB:-orbit_test}"
ORBIT_DB_USER="${ORBIT_DB_USER:-orbit}"
ORBIT_DB_PASSWORD="${ORBIT_DB_PASSWORD:-orbit_dev}"
