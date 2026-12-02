---
description: "Start or resume an Orbit product feature through Spec Kit, implementation, and evidence gates."
argument-hint: "<feature description or spec id>"
---

# Orbit Feature

User input: `$ARGUMENTS`

Do not write product code until the specification and tasks exist.

1. Read `.specify/memory/constitution.md`.
2. If there is no spec for this feature, run `/speckit-specify` with the input.
3. If the spec has unresolved ambiguity, run `/speckit-clarify` and update it.
4. Run `/speckit-plan`, then `/speckit-tasks`.
5. Run `/speckit-analyze`; stop on blocking inconsistencies.
6. Create `docs/evidence/<feature>/<date>/manifest.md` from the plan.
7. Implement task by task. Use TDD where practical and the relevant Orbit skill
   (`orbit-spring-modulith` or `orbit-wechat-miniapp`).
8. Run `make verify` and feature-specific checks; write real logs with
   `scripts/collect-evidence.sh` or `tee`.
9. Report exact commands, exit codes, artifact paths, and any blocked checks.
   Do not claim success without evidence.
