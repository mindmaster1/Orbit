# Environment Bootstrap Evidence — 2026-12-02

Commit: **not created** (git identity/authentication pending).
Environment: macOS 27.2.1 arm64, local user-level toolchain, native MySQL 8.4.13.

## Checks

| Check | Exact command | Exit | Artifact | Verdict |
|---|---|---|---|---|
| Toolchain versions | `scripts/collect-evidence.sh` → `versions.txt` | 0 | `versions.txt` | PASS |
| Spec Kit integration | `specify integration status` | 0 | `spec-kit-status.log` | PASS |
| Superpowers plugin | `claude plugin list` | 0 | `superpowers-status.log` | PASS |
| MySQL install | `scripts/db/install.sh` | 0 (see note) | `mysql-install.log` | PASS |
| MySQL health | `scripts/db/status.sh` | 0 | `db-health.log` | PASS |
| Flyway migrations | query `flyway_schema_history` | 0 | `flyway-history.log` | PASS |
| Backend verify | `cd apps/server && ./mvnw -B verify` | 0 | `backend-verify.log` | PASS |
| Backend health | `scripts/check-backend-health.sh` | 0 | `backend-health.log` | PASS |
| Canonical gate | `make verify` | 0 | `make-verify.log` | PASS |
| YAML syntax | Ruby YAML parse of CI/compose/pnpm files | 0 | `yaml-validation.log` | PASS |
| Frontend install | `pnpm install --frozen-lockfile` | 0 | `frontend-install.log` | PASS |
| Frontend build | `pnpm build:weapp` | 0 | `frontend-build.log` | PASS |
| Secret scan | `scripts/check-secrets.sh` | 0 | `secret-scan.log` | PASS |
| Git state | `git status --short` | 0 | `git-status.txt` | RECORDED |
| DevTools open attempt | `cli open --project apps/miniapp` | 255 | `devtools-smoke.log` | BLOCKED |

### Notes

- Versions: Temurin 21.0.13.1, Maven 3.9.16, Node 22.23.5, pnpm 12.25.1,
  gh 2.106.0, uv 0.13.12, Spec Kit 1.4.6, MySQL 8.4.13.
- Spec Kit: integration `claude`, 9 `speckit-*` skills, no modified/missing managed
  files.
- Superpowers: 7.0.2, project scope, enabled, 15 skills.
- MySQL tarball: `mysql-8.4.13.1-macos15-arm64.tar.gz`,
  SHA256 `037e10356421005ad693e62dba823912861f5949facfe7aeca56626d29e01b89`.
  The install log was captured with `tee` and does not contain a synthetic exit
  code; success is corroborated by `db-health.log` and `flyway-history.log`.
- Flyway: V1 bootstrap, V2 Modulith event publication, V3 UUID binary — all
  `success=1`.
- Backend: 2 tests, 0 failures, 0 errors; `BUILD SUCCESS`.
- Backend health: the packaged jar started on port 18080; `/actuator/health`
  returned `{"groups":["liveness","readiness"],"status":"UP"}`; Tomcat started
  with MySQL 8.4.13 in about 2.1 seconds.
- Canonical gate: `make verify` exited 0 and produced `mysqld is alive`,
  `BUILD SUCCESS`, and `Compiled successfully` in `make-verify.log`.
- Frontend: Webpack compiled successfully; `dist/` generated (about 340K).
- YAML: `.github/workflows/ci.yml`, `infra/docker-compose.yml`, and
  `apps/miniapp/pnpm-workspace.yaml` parse successfully.
- Secret scan: 0 hits. `.claude/settings.local.json` is gitignored and not scanned.
- Git: repository initialized; 126 bootstrap files are staged and secret-scanned; no
  commit created because `gh` authentication and the git commit identity are still
  missing. The staged tree is ready for the initial commit once those are provided.
- DevTools: the CLI attempted to open the project but failed with exit 255 because
  the IDE's `.cli` service file is not initialized. This is a setup/login issue,
  not a miniapp build failure; no rendering claim is made.

## Not run / blocked

| Check | Reason | Needed to run |
|---|---|---|
| GitHub private repo + push | `gh` not authenticated; git `user.name/email` unset | `gh auth login`, configure identity |
| GitHub Actions CI | No remote repository | Push after authentication |
| WeChat DevTools rendering | CLI failed: IDE `.cli` service file missing; requires GUI login/settings | Open DevTools manually, log in, enable the CLI service port, replace `touristappid`, then retry `make devtools` |
| Production deployment | No server, HTTPS domain, or ICP filing | Deferred by design |

## Conclusion

Local environment bootstrap is verified. Remote GitHub/CI and WeChat rendering are
explicitly unverified, not failed. No secret was found in the project tree.
