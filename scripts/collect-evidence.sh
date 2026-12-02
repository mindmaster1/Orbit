#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FEATURE="${ORBIT_EVIDENCE_FEATURE:-env-setup}"
DATE_STR="${ORBIT_EVIDENCE_DATE:-$(date +%F)}"
EVIDENCE_DIR="${ORBIT_EVIDENCE_DIR:-$ROOT/docs/evidence/$FEATURE/$DATE_STR}"
mkdir -p "$EVIDENCE_DIR"

export PATH="$HOME/.local/opt/mysql/bin:$HOME/.local/opt/node/bin:$HOME/.local/bin:$PATH"
export JAVA_HOME="$(/usr/libexec/java_home -v 21 2>/dev/null)"

FAILURES=0

# run <log-name> <command...>
# Writes the exact command, UTC timestamps, combined output, and exit code.
run() {
  local name="$1"
  shift
  local tmp="$EVIDENCE_DIR/.${name}.tmp"
  local file="$EVIDENCE_DIR/$name"

  {
    echo "# command: $*"
    echo "# cwd: $ROOT"
    echo "# started_utc: $(date -u +%FT%TZ)"
    echo
    "$@" 2>&1
    local code=$?
    echo
    echo "# exit_code: $code"
    echo "# finished_utc: $(date -u +%FT%TZ)"
    echo "__ORBIT_EXIT_CODE__:$code"
  } >"$tmp"

  local code
  code="$(grep -o '__ORBIT_EXIT_CODE__:[0-9]*' "$tmp" | tail -1 | cut -d: -f2)"
  grep -v '__ORBIT_EXIT_CODE__:' "$tmp" >"$file"
  rm -f "$tmp"

  if [ "$code" -ne 0 ]; then
    echo "[evidence] FAIL $name (exit $code) -> $file"
    FAILURES=$((FAILURES + 1))
  else
    echo "[evidence] ok   $name (exit 0) -> $file"
  fi
}

run versions.txt bash -lc '
  echo "java:"; java -version 2>&1 | head -1
  echo "maven:"; mvn -version 2>&1 | head -1
  echo "node: $(node -v)"
  echo "pnpm: $(pnpm -v)"
  echo "gh: $(gh --version | head -1)"
  echo "uv: $(uv --version)"
  echo "specify: $(specify --version 2>/dev/null || echo missing)"
  echo "mysql: $(mysql --version 2>/dev/null || echo missing)"
'

run spec-kit-status.log bash -lc '
  specify --version
  echo "--- integration ---"
  specify integration status 2>&1 || true
  echo "--- claude skills ---"
  find .claude/skills -maxdepth 2 -name SKILL.md | sort
  echo "--- specify files ---"
  find .specify -maxdepth 2 -type f | sort | head -40
'

run superpowers-status.log bash -lc '
  claude plugin list
  echo "--- details ---"
  claude plugin details superpowers@claude-plugins-official 2>&1 | head -60
'

run db-health.log bash "$ROOT/scripts/db/status.sh"

run flyway-history.log bash -lc '
  "$HOME/.local/opt/mysql/bin/mysql" \
    --protocol=socket \
    --socket="$HOME/.local/var/mysql-orbit/mysql.sock" \
    -uroot orbit \
    -e "SELECT installed_rank, version, description, success FROM flyway_schema_history ORDER BY installed_rank;"
'

run frontend-install.log bash -lc 'cd "$0/apps/miniapp" && pnpm install --frozen-lockfile' "$ROOT"
run frontend-check.log bash -lc 'cd "$0/apps/miniapp" && pnpm check' "$ROOT"
run frontend-build.log bash -lc 'cd "$0/apps/miniapp" && pnpm build:weapp' "$ROOT"
run backend-verify.log bash -lc 'cd "$0/apps/server" && ./mvnw -B verify' "$ROOT"
run backend-health.log bash "$ROOT/scripts/check-backend-health.sh"
run yaml-validation.log bash -lc '
  cd "$0"
  for f in .github/workflows/*.yml; do
    ruby -ryaml -e "YAML.load_file(ARGV[0]); puts \"#{ARGV[0]} OK\"" "$f"
  done
  ruby -ryaml -e "YAML.load_file(\"infra/docker-compose.yml\"); puts \"docker-compose.yml OK\""
  ruby -ryaml -e "YAML.load_file(\"apps/miniapp/pnpm-workspace.yaml\"); puts \"pnpm-workspace.yaml OK\""
' "$ROOT"

run secret-scan.log bash "$ROOT/scripts/check-secrets.sh"
run git-status.txt bash -lc 'cd "$0" && git status --short && echo "--- log ---" && (git log --oneline -5 2>&1 || true)' "$ROOT"

echo
if [ "$FAILURES" -ne 0 ]; then
  echo "Evidence generation finished with $FAILURES failing checks."
  exit 1
fi
echo "Evidence generation finished; all checks passed."
