#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# High-signal patterns only. Local dev defaults such as orbit_dev are not secrets.
PATTERNS=(
  'sk-[A-Za-z0-9_-]{20,}'
  'ghp_[A-Za-z0-9]{30,}'
  'github_pat_[A-Za-z0-9_]{20,}'
  'xox[baprs]-[A-Za-z0-9-]{10,}'
  'AIza[0-9A-Za-z_-]{35}'
  'AKIA[0-9A-Z]{16}'
  'LTAI[0-9A-Za-z]{12,}'
  'ANTHROPIC_AUTH_TOKEN[[:space:]]*[:=][[:space:]]*[^[:space:]#]+'
  'WECHAT_APP_SECRET[[:space:]]*[:=][[:space:]]*[^[:space:]#]+'
  'AppSecret[[:space:]]*[:=][[:space:]]*[^[:space:]#]+'
  'BEGIN ([A-Z0-9 ]+ )?PRIVATE KEY'
)

FILES=()
while IFS= read -r -d '' file; do
  case "$file" in
    apps/miniapp/pnpm-lock.yaml|package-lock.json|yarn.lock) continue ;;
  esac
  FILES+=("$file")
done < <(git ls-files -z -co --exclude-standard)

if [ ${#FILES[@]} -eq 0 ]; then
  echo "OK: no tracked or untracked files to scan"
  exit 0
fi

MATCHES=""
for pattern in "${PATTERNS[@]}"; do
  FOUND="$(grep -nE -I -- "$pattern" "${FILES[@]}" 2>/dev/null || true)"
  if [ -n "$FOUND" ]; then
    MATCHES="${MATCHES}${FOUND}"$'\n'
  fi
done

if [ -n "$MATCHES" ]; then
  echo "FAIL: potential secret patterns found (file:line only, values redacted):"
  printf '%s' "$MATCHES" | sed -E 's/^([^:]+:[0-9]+):.*/  \1/' | sort -u
  exit 1
fi

echo "OK: no secret patterns found in ${#FILES[@]} files"
