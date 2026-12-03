# Local Development Runbook

## 1. Start the database

```bash
make db-start
make db-status
```

Expected: `mysqld is alive`, version `8.4.13`, database `orbit` listed.

First-time only:

```bash
make db-install
```

## 2. Run the backend

```bash
cd apps/server
./mvnw spring-boot:run
```

Default endpoint: `http://127.0.0.1:8080`.
Health: `http://127.0.0.1:8080/actuator/health`.

Datasource defaults come from `application.yml`:

```text
jdbc:mysql://127.0.0.1:3306/orbit
user=orbit password=orbit_dev
```

Override with `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `SERVER_PORT`. Never use the
dev defaults in production.

## 3. Run the mini program

```bash
cd apps/miniapp
pnpm install --frozen-lockfile
pnpm dev:weapp      # watch mode; or pnpm build:weapp for a one-shot build
```

Open in WeChat DevTools:

```bash
make devtools
```

- `project.config.json` has `miniprogramRoot: "./dist"`.
- AppID is `wx64f26c01d554b32c` (personal mini program).
- Local API calls to `http://127.0.0.1` need DevTools domain-check bypass. Do not
  treat that as production configuration.

## 4. Verification gate

```bash
make verify        # DB + backend verify + frontend build
make secret-scan   # no secrets in tracked/untracked files
make evidence      # regenerate env-setup logs
```

## Troubleshooting

### MySQL did not start

```bash
tail -n 100 ~/.local/var/mysql-orbit/error.log
```

- Port 3306 in use: stop the other MySQL or set `ORBIT_MYSQL_PORT`.
- Data dir not empty after a failed init: move
  `~/.local/var/mysql-orbit` aside and rerun `make db-install`.

### Backend fails at startup

- Check MySQL: `make db-status`.
- Check Flyway history: `flyway-history.log` in the evidence directory.
- Do not change `ddl-auto` to `update`; add a forward migration instead.

### Frontend install blocked

pnpm 12 blocks dependency build scripts by default. `apps/miniapp/pnpm-workspace.yaml`
has `allowBuilds`; add newly reported native packages there, not to `package.json`.

### DevTools shows a blank page or domain error

- Confirm `pnpm build:weapp` produced `dist/app.json`.
- In DevTools: Details → Local Settings → disable legal-domain checking for local dev.
- Preview and real-device debugging use AppID `wx64f26c01d554b32c`; the DevTools
  account must be a developer of this mini program.

## CI parity

CI runs:

```bash
cd apps/server && ./mvnw -B verify        # with MySQL 8.4 service
cd apps/miniapp && pnpm install --frozen-lockfile && pnpm build:weapp
```

No deployment job exists until a server, HTTPS domain, and ICP filing are ready.
