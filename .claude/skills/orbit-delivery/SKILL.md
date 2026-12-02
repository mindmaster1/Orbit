---
name: orbit-delivery
description: "Use when starting or resuming an Orbit product feature. Routes the work through Spec Kit artifacts, Superpowers execution discipline, and the Orbit evidence gate. Does not replace Spec Kit or Superpowers."
user-invocable: true
disable-model-invocation: false
---

# Orbit Delivery

This is a thin routing layer. Spec Kit owns specification artifacts; Superpowers
owns execution discipline; this skill only enforces the order and the evidence gate.

## When to use

- A new product feature is requested.
- Resuming a feature whose `specs/<feature>/` directory already exists.
- Not for one-off environment/bootstrap work; those still need evidence, but do not
  require a feature spec.

## Required order

1. Read `.specify/memory/constitution.md` and the current feature's `spec.md`,
   `plan.md`, and `tasks.md`.
2. If no spec exists: `/speckit-specify` with the user's requirement.
3. If requirements are ambiguous: `/speckit-clarify`, then update the spec.
4. `/speckit-plan` and `/speckit-tasks`.
5. `/speckit-analyze` before implementation; resolve blocking inconsistencies.
6. Implement with TDD where practical. Use Superpowers
   `test-driven-development`, `systematic-debugging`, `requesting-code-review`,
   and `verification-before-completion`.
7. Run `make verify` plus feature-specific checks. Use `orbit-evidence` to write
   `docs/evidence/<feature>/<date>/manifest.md`.
8. Quality review, security review, then release.

## Stop conditions

Stop and report instead of proceeding when:

- the spec has no testable acceptance criteria;
- plan and tasks contradict the spec or constitution;
- a required check fails;
- a secret or credential would enter the repo or a log;
- a WeChat capability is assumed but not available to a personal-subject AppID.

## Evidence handoff

A feature is not "done" until the manifest lists the exact commands, exit codes,
artifact paths, and any failed/skipped checks. No artifact means "not verified".
