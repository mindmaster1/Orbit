---
description: "Run the Orbit verification gate and regenerate evidence logs. Reports only what actually ran."
argument-hint: "[optional feature slug]"
---

# Orbit Verify

Feature: `$ARGUMENTS` (optional)

1. Ensure MySQL is running: `make db-status`; if it fails, run `make db-start`
   and retry once.
2. Run `make verify`. Capture the full output.
3. Run `make secret-scan`.
4. If a feature slug is provided, write/update
   `docs/evidence/<feature>/<date>/manifest.md`; otherwise update the env-setup
   manifest.
5. Report:
   - each exact command;
   - exit code;
   - test counts / build result;
   - artifact paths;
   - failed or skipped checks.

Do not fix failures unless the user explicitly asks. Do not write "passed" for a
check that did not run. If WeChat rendering was not inspected in DevTools, say so.
