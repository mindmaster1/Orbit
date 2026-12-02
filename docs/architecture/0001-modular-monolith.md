# ADR 0001: Modular Monolith with Spring Modulith

- **Status**: Accepted
- **Date**: 2026-12-02
- **Deciders**: Orbit architect

## Context

Orbit is a solo-architect, agent-driven project. The backend must support a
timeline planner, recurring check-ins, reports, and a later AI module. The stated
long-term direction is microservices, but there is no team, no production traffic,
and no operational platform yet. Starting with independently deployable services
would add service discovery, network contracts, distributed tracing, and multiple
CI/deploy units before the domain is understood.

## Decision

Build one deployable Spring Boot application with **package-level modules enforced
by Spring Modulith**. Use Spring Modulith events for cross-module side effects and
an `api`/`internal` package split so each module has a clear future service seam.

```text
com.orbit
├── auth/       -> common
├── schedule/   -> common
├── checkin/    -> schedule, common
├── report/     -> schedule, checkin, ai, common
├── ai/         -> common
└── common/     open shared kernel
```

- `ModularityTests` verifies the dependency graph in every backend build.
- Cross-module calls use published API types or events; `internal` packages are
  never imported across modules.
- The Spring Modulith event publication registry is persisted in MySQL; its schema
  is managed by Flyway (V2/V3).
- Deployment is a single JAR (plus MySQL) until extraction criteria are met.

## Consequences

**Positive**

- One build, one test command, one deploy unit; low local/CI cost.
- Module boundaries are executable, not just documentation.
- The future split can follow existing module seams and event contracts.
- The AI module can be added and later extracted independently.

**Negative**

- A single process is a single failure domain.
- Modules share one database; cross-module queries must be deliberate.
- Extraction later still requires data ownership and contract work.

## Extraction criteria

Extract a module into a service only when at least one is true:

1. It needs independent scaling or a different availability target.
2. It has a separate release cadence or ownership boundary.
3. It requires data isolation for compliance/security.
4. A measured bottleneck cannot be resolved inside the monolith.

The extraction must be an ADR with an API contract, data ownership plan, and
rollback strategy. Do not split preemptively.

## Revisit triggers

- A second engineer/team joins and module ownership becomes real.
- AI workloads require independent GPU/provider routing or long-running workers.
- Report aggregation outgrows the request path and needs a separate worker.
- WeChat/regulatory requirements force data isolation.
