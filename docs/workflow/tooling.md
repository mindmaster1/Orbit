# Toolchain and Reproduction Notes

## Versions

| Tool | Version | Location / entry |
|---|---|---|
| macOS | 27.2.1 arm64 | host |
| JDK | Temurin 21.0.13.1 | `~/Library/Java/JavaVirtualMachines/temurin-21.jdk` |
| Maven | 3.9.16 | `~/.local/opt/apache-maven-3.9.16`, `~/.local/bin/mvn` |
| Node | 22.23.5 | `~/.local/opt/node` |
| pnpm | 12.25.1 | Node global |
| gh | 2.106.0 | `~/.local/bin/gh` |
| uv | 0.13.12 | `~/.local/bin/uv` |
| Spec Kit | 1.4.6 | `uv tool install specify-cli` |
| Superpowers | 7.0.2 | `claude plugin install ... --scope project` |
| Spring Boot | 4.1.3 | `apps/server/pom.xml` |
| Spring Modulith | 2.1.1 | BOM in `pom.xml` |
| Taro | 4.3.3 | `apps/miniapp/package.json` |
| MySQL | 8.4.13 (package 8.4.13.1) | `~/.local/opt/mysql` |
| WeChat DevTools | installed | `/Applications/wechatwebdevtools.app` |

The shell block in `~/.zshrc` adds Node, MySQL, and local binaries to `PATH` and
sets `JAVA_HOME`. The Makefile also exports these paths, so `make` works from a
non-login shell.

## Why not Homebrew/SDKMAN

- `sudo` requires a password and is not available to the agent non-interactively.
- SDKMAN requires Bash 4; macOS ships Bash 3.2. JDK and Maven were installed from
  official tarballs instead.
- fnm's installer required Homebrew, so Node was installed from the official
  nodejs.org tarball.

## Spec Kit

```bash
uv tool install specify-cli
specify init --here --force --non-interactive --integration claude
specify integration status
```

- Integration key is `claude`; commands are installed as skills under
  `.claude/skills/speckit-*`.
- `--force` merges into a non-empty directory. Do not re-run it over a dirty tree
  without auditing `git status`.

## Superpowers

```bash
claude plugin install superpowers@claude-plugins-official -y --scope project
claude plugin list
```

- Project-scope installation enables the plugin for this repository; the plugin
  code lives in the Claude plugin cache.
- Skills load at session start or after `/reload-plugins`.

## Local MySQL

```bash
./scripts/db/install.sh
./scripts/db/start.sh
./scripts/db/status.sh
./scripts/db/stop.sh
```

- Base directory: `~/.local/var/mysql-orbit`.
- Data directory: `~/.local/var/mysql-orbit/data` (must be empty for initialization).
- Config, socket, PID, and error log live in the base directory, not the data dir.
- Root has an empty password and binds to `127.0.0.1` only; this is local-dev only.
- Development database/user: `orbit` / `orbit` / `orbit_dev` (not a production secret).
- Tarball SHA256 is recorded in `docs/evidence/env-setup/2026-12-02/mysql-install.log`.

## Known workarounds

1. **Taro `--platforms` bug**: the init CLI does not forward `--platforms` to the
   command handler. The project was generated via Taro's `Project` API with
   `platforms: ['weapp']`; do not rely on the CLI flag.
2. **Taro nested git**: init created `apps/miniapp/.git`; it was moved out so the
   monorepo owns the repository.
3. **pnpm 12 build approvals**: `pnpm-workspace.yaml` contains `allowBuilds` for
   `@tarojs/binding`, `esbuild`, and related native packages. pnpm 12 ignores the
   old `package.json` `pnpm` field.
4. **Hibernate 7 UUID mapping**: UUID columns are `BINARY(16)`, not `VARCHAR(36)`.
   Spring Modulith's appendix DDL is older; V3 aligns the tables.
5. **Spring Boot version**: 4.1.3 pairs with Modulith 2.1.1. Initializr's 4.2.0
   recipe currently pins a Modulith milestone; revisit after Initializr updates.
6. **WeChat DevTools**: local rendering may need IDE login and the real personal
   AppID; domain checks can be bypassed locally but not in production.

## Secrets

- `.env`, `.env.*` (except `.env.example`), `.claude/settings.local.json`, keys, and
  AppSecret are gitignored.
- `make secret-scan` scans tracked and untracked non-ignored files and prints only
  file:line for matches.
- Never paste a real token or AppSecret into chat, specs, logs, or evidence.
