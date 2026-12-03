# Orbit — Claude Project Rules

## Read first

1. `.specify/memory/constitution.md` — highest project authority.
2. The current feature's `specs/<feature>/spec.md`, `plan.md`, `tasks.md`.
3. `docs/workflow/delivery.md` — stage gates and evidence contract.

If these conflict, stop and report the conflict instead of choosing silently.

## Project map

- `apps/server` — Java 21, Spring Boot 4.1.3, Spring Modulith 2.1.1, JPA (`ddl-auto: validate`), Flyway, MySQL 8.4.
  - Modules under `com.orbit`: `auth`, `schedule`, `checkin`, `report`, `ai` (reserved), `common` (`OPEN` shared kernel).
  - Dev DB is `orbit`; automated tests run against isolated `orbit_test` via `src/test/resources/application.yml` (`TEST_DB_URL`).
- `apps/miniapp` — Taro 4.3.3, React 18, TypeScript (`noImplicitAny` + `strictNullChecks` + `moduleResolution: bundler`), Sass, WeChat `weapp` target.
- `docs/evidence/` — generated audit trail; never fabricate or hand-write results.
- `.specify/` — Spec Kit templates, scripts, constitution.
- `.claude/skills/` — 9 `speckit-*` skills + 4 `orbit-*` domain skills.
- `.claude/agents/` — 6 project-specific reviewers/engineers.
- `.claude/commands/` — `orbit-feature` / `orbit-verify` / `orbit-release`.
- `.github/workflows/` — split CI pipelines: `guard.yml` (secret scan), `backend.yml` (MySQL 8.4 + `mvnw verify`), `miniapp.yml` (`pnpm check` + `pnpm build:weapp`).

## Non-negotiables

1. **Spec before feature code.** Run `/speckit-specify` → `/speckit-plan` →
   `/speckit-tasks` before implementing a product feature. Infrastructure/bootstrap
   changes may proceed directly but still need verification evidence.
2. **No fabricated verification.** Every "passed / built / deployed / verified"
   claim must point to a command exit code, log file, CI run URL, or screenshot.
   If it was not run, write "not run".
3. **No secrets in the repo.** `.env`, `.env.*` (except `.env.example`),
   `.claude/settings.local.json`, `project.private.config.json`, AppSecret,
   API tokens, and private keys are forbidden. Run `make secret-scan` before
   commits. Never echo secret values into evidence logs.
4. **Module boundaries.** Cross-module access only through published `api/` types
   or Spring Modulith events. Never import another module's `internal` package.
   `ModularityTests` must stay green.
5. **Forward-only migrations & UTC persistence.** Never edit an applied Flyway
   migration; add the next `V<n>__*.sql` (real domain schema starts at `V4+`).
   Keep JDBC `serverTimezone=UTC` and `hibernate.jdbc.time_zone=UTC`; handle
   schedule semantics explicitly in `Asia/Shanghai`.
6. **Local/CI parity.** `make verify` is the default gate (`db-status` +
   `backend-verify` + `frontend-check` + `frontend-build`). CI runs the same
   checks via `guard.yml`, `backend.yml`, and `miniapp.yml`.
7. **WeChat personal subject.** Do not design around phone-number quick login,
   enterprise payment, or long-term subscription messages. AppID is configuration;
   AppSecret is server-only.
8. **Code comments & Chinese prose.** When writing or outputting code across the
   project, add clear comments on relevant classes/methods and necessary lines
   (key business logic, boundary conditions, non-obvious decisions) to support
   future maintenance and extension. Prefer Chinese for comments and non-code
   explanatory text (keeping code identifiers and technical terms intact).

## Commands

```bash
make env                         # toolchain versions
make db-install                  # install/init local MySQL (orbit + orbit_test)
make db-start                    # start local MySQL
make db-status                   # MySQL health + orbit/orbit_test check
make backend-test                # backend tests (against orbit_test)
make backend-verify              # backend tests + Spring Boot package
make backend-health              # start packaged JAR and check /actuator/health
make frontend-check              # tsc --noEmit + eslint + stylelint
make frontend-build              # Taro weapp build into dist/
make verify                      # DB + backend + frontend check + frontend build
make secret-scan                 # scan tracked/untracked non-ignored files
make evidence                    # regenerate env-setup evidence logs
make evidence FEATURE=<slug>     # collect evidence under docs/evidence/<slug>/<date>/
make devtools                    # open apps/miniapp in WeChat DevTools
```

## Delivery workflow

- `/speckit-constitution` — only when amending project principles.
- `/speckit-specify` — feature spec with acceptance criteria and non-goals.
- `/speckit-clarify` — resolve ambiguity before planning.
- `/speckit-plan` — architecture, API, data, test design.
- `/speckit-tasks` — dependency-ordered tasks.
- `/speckit-analyze` — cross-artifact consistency check.
- `/speckit-implement` — execute tasks.
- Use Superpowers for brainstorming, debugging, TDD, code review, and
  verification-before-completion.
- Use `orbit-*` skills only for project-specific constraints; do not duplicate
  Spec Kit or Superpowers methodology.

## Evidence contract

`docs/evidence/<feature>/<date>/manifest.md` lists each check:

| Check | Exact command | Exit code | Artifact |
|---|---|---|---|
| example | `cd apps/server && ./mvnw -B verify` | 0 | `backend-verify.log` |

Logs are generated by `scripts/collect-evidence.sh` or `tee`, not typed by hand.
A PR without an evidence manifest is not ready for review.

## Current known state

- Bootstrap versions: JDK 21.0.13.1, Maven 3.9.16, Node 22.23.5, pnpm 12.25.1,
  Spring Boot 4.1.3, Spring Modulith 2.1.1, Taro 4.3.3, MySQL 8.4.13.
- Local MySQL runs from `~/.local/var/mysql-orbit` with `orbit` (dev) and
  `orbit_test` (test); scripts in `scripts/db/`.
- GitHub remote `origin` (`mindmaster1/Orbit`) is connected with default branch
  `master`; CI is split into `guard.yml`, `backend.yml`, and `miniapp.yml`.
- Miniapp AppID is `wx64f26c01d554b32c`; WeChat DevTools rendering smoke is
  pending IDE login and CLI service port enablement.
