---
name: orbit-spring-modulith
description: "Use when implementing or reviewing Orbit backend work. Covers Spring Boot 4.1.x + Spring Modulith boundaries, package layout, Flyway rules, MySQL/Hibernate specifics, API conventions, and backend verification."
user-invocable: true
disable-model-invocation: false
---

# Orbit Spring Modulith

## Module map

```text
com.orbit
├── auth/       -> common
├── schedule/   -> common
├── checkin/    -> schedule, common
├── report/     -> schedule, checkin, ai, common
├── ai/         -> common
└── common/     open shared kernel
```

- One deployable Spring Boot application; package-level modules enforced by
  Spring Modulith.
- Expose cross-module types from `api/`; keep implementations in `internal/`.
  Never import another module's `internal` package.
- Use application events for cross-module side effects when synchronous coupling
  is not required.
- `ModularityTests` must pass; add a module to the graph only with an ADR update.

## Backend conventions

- Java 21, Spring Boot 4.1.x, Spring Modulith 2.1.x, Spring Data JPA, Flyway,
  MySQL 8.4.
- REST endpoints under `/api/v1`; validate request DTOs; return stable error
  envelopes (introduce the envelope with the first API feature).
- Store instants in UTC; schedule semantics use `Asia/Shanghai`.
- Configuration via environment variables: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`,
  `SERVER_PORT`. Never hardcode real credentials.

## Database rules

- Flyway migrations are forward-only. Never edit an applied migration; add
  `V<n>__description.sql`.
- Real domain schema starts at V4 or later; V1–V3 are bootstrap/Modulith tables.
- Hibernate 7 maps `UUID` to `BINARY(16)` on MySQL. Keep entity mappings and DDL
  consistent; do not follow older `VARCHAR(36)` examples.
- `spring.jpa.hibernate.ddl-auto=validate`; schema changes go through Flyway.

## Verification

```bash
make db-start
cd apps/server && ./mvnw -B verify
```

`verify` runs `ModularityTests` and the Spring context test against MySQL. CI uses
the same command with a MySQL service container. Record the log via `make evidence`.
