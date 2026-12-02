# Changelog

All notable changes to Orbit are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Monorepo bootstrap: `apps/server`, `apps/miniapp`, `docs`, `specs`, `scripts`.
- Spring Boot 4.1.3 + Spring Modulith 2.1.1 modular monolith with auth, schedule,
  checkin, report, ai, and common module boundaries.
- Taro 4.3.3 + React 18 + TypeScript WeChat mini program shell; `build:weapp` passes.
- User-level MySQL 8.4 install/start/stop/status scripts and Flyway bootstrap +
  Modulith event publication migrations.
- Spec Kit 1.4.6 Claude integration and Superpowers 7.0.2 project plugin.
- Evidence, secret-scan, Makefile, and GitHub Actions bootstrap.
- Project constitution and Claude collaboration rules.

### Known blockers

- GitHub private repository and first push require `gh auth login` and a git
  commit identity.
- Miniapp AppID is `touristappid` until replaced by the personal AppID.
- WeChat DevTools render smoke test requires an interactive IDE login.
- CI has not run yet because no remote repository exists.
