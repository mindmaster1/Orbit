## Summary

<!-- What user-visible or engineering outcome does this PR deliver? -->

## Spec traceability

- [ ] `specs/<feature>/spec.md` (acceptance criteria referenced below)
- [ ] `specs/<feature>/plan.md`
- [ ] `specs/<feature>/tasks.md`

Acceptance criteria covered: <!-- AC-1, AC-2 -->

## Verification evidence

| Check | Exact command | Exit code | Artifact / CI run |
|---|---|---|---|
| Backend | `cd apps/server && ./mvnw -B verify` | | `docs/evidence/...` |
| Frontend | `cd apps/miniapp && pnpm build:weapp` | | `docs/evidence/...` |
| DB | `make db-status` | | `docs/evidence/...` |
| Manual / DevTools | | | screenshot path |

- [ ] Every "passed" claim above points to a generated artifact, not a hand-written statement.
- [ ] Failed or skipped checks are recorded explicitly.

## Security

- [ ] No AppSecret, token, `.env`, `.claude/settings.local.json`, or private key is included.
- [ ] `make secret-scan` passes.
- [ ] New dependencies were reviewed for known issues.
- [ ] Mini-program platform constraints (personal subject, request domains) were considered.

## Review

- [ ] Quality review completed.
- [ ] Security review completed.
- [ ] Rollback or follow-up notes recorded.

## Notes

<!-- Known limitations, deferred work, or follow-ups. -->
