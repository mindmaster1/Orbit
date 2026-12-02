# Evidence

This directory is the audit trail for the delivery workflow. It is not a place for
hand-written claims.

## Naming

```text
docs/evidence/<feature>/<YYYY-MM-DD>/
```

Environment bootstrap uses `docs/evidence/env-setup/<date>/`.

## Rules

1. Logs are produced by a command (`scripts/collect-evidence.sh`, `tee`,
   `./mvnw ... | tee ...`), never typed by hand.
2. `manifest.md` indexes each check: exact command, exit code, artifact path, verdict.
3. A claim of "passed/built/verified" must point to a file, CI run URL, or
   screenshot. If not run, write "not run".
4. Failures and skipped checks are recorded, not omitted.
5. Secrets are never written to evidence. Use `make secret-scan` before committing.
6. CI evidence is valid only for the commit it ran against; record the run URL.

## Current bootstrap evidence

`env-setup/2026-12-02/` contains:

- `manifest.md` — summary and blockers
- `versions.txt`
- `spec-kit-status.log`
- `superpowers-status.log`
- `mysql-install.log` (includes tarball SHA256)
- `db-health.log`
- `flyway-history.log`
- `backend-verify.log`
- `backend-health.log`
- `make-verify.log`
- `yaml-validation.log`
- `frontend-install.log`
- `frontend-build.log`
- `secret-scan.log`
- `devtools-smoke.log` (failed attempt; blocked on IDE initialization)
- `git-status.txt`

DevTools rendering, GitHub repository creation, and CI execution are not yet
verified because they require interactive authentication/remote setup.
