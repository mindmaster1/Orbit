---
description: "Prepare an Orbit release: version, changelog, evidence/CI checks, tag checklist, and rollback note. Requires explicit human approval before push/tag."
argument-hint: "<version e.g. 0.2.0>"
---

# Orbit Release

Target version: `$ARGUMENTS`

1. Confirm the working tree is clean and the branch/PR is ready.
2. Confirm CI is green for the commit; record the run URL.
3. Confirm the feature evidence manifest exists and all checks are PASS or waived.
4. Confirm quality and security reviews have no unresolved BLOCK findings.
5. Update version references and `CHANGELOG.md` using SemVer.
6. Write release notes: changes, migrations, known limitations, rollback.
7. Run `make verify` one final time and record the log.
8. Present the exact tag/push commands and wait for explicit human approval.

Never push, tag, or claim a deployment without approval and a real deployment/
CI artifact.
