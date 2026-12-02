SHELL := /bin/bash
ROOT := $(CURDIR)

export PATH := $(HOME)/.local/opt/mysql/bin:$(HOME)/.local/opt/node/bin:$(HOME)/.local/bin:$(PATH)
export JAVA_HOME := $(shell /usr/libexec/java_home -v 21 2>/dev/null)

.PHONY: help env db-install db-start db-stop db-status backend-test backend-verify backend-health backend-run frontend-install frontend-check frontend-build frontend-dev verify evidence secret-scan devtools

help:
	@echo "Orbit targets:"
	@echo "  env              print toolchain versions"
	@echo "  db-install       install/initialize local MySQL (user-level)"
	@echo "  db-start         start local MySQL"
	@echo "  db-stop          stop local MySQL"
	@echo "  db-status        show MySQL health and orbit database"
	@echo "  backend-test     run backend tests"
	@echo "  backend-verify   run backend tests and package"
	@echo "  backend-health   start jar and check /actuator/health"
	@echo "  backend-run      run Spring Boot locally"
	@echo "  frontend-install install miniapp dependencies"
	@echo "  frontend-check   run miniapp typecheck, eslint, and stylelint"
	@echo "  frontend-build   build WeChat miniapp into dist/"
	@echo "  frontend-dev     build miniapp in watch mode"
	@echo "  verify           DB + backend + frontend gate"
	@echo "  evidence         regenerate env-setup evidence logs"
	@echo "  secret-scan      scan tracked/untracked files for secrets"
	@echo "  devtools         open miniapp in WeChat DevTools"

env:
	@echo "Java:"; java -version 2>&1 | head -1
	@echo "Maven:"; mvn -version 2>&1 | head -1
	@echo "Node: $$(node -v)"
	@echo "pnpm: $$(pnpm -v)"
	@echo "gh: $$(gh --version | head -1)"
	@echo "uv: $$(uv --version)"
	@echo "specify: $$(specify --version 2>/dev/null || echo missing)"
	@echo "mysql: $$(mysql --version 2>/dev/null || echo missing)"

db-install:
	./scripts/db/install.sh

db-start:
	./scripts/db/start.sh

db-stop:
	./scripts/db/stop.sh

db-status:
	./scripts/db/status.sh

backend-test:
	cd apps/server && ./mvnw -B test

backend-verify:
	cd apps/server && ./mvnw -B verify

backend-health:
	./scripts/check-backend-health.sh

backend-run:
	cd apps/server && ./mvnw spring-boot:run

frontend-install:
	cd apps/miniapp && pnpm install --frozen-lockfile

frontend-check:
	cd apps/miniapp && pnpm check

frontend-build:
	cd apps/miniapp && pnpm build:weapp

frontend-dev:
	cd apps/miniapp && pnpm dev:weapp

verify: db-status backend-verify frontend-check frontend-build

evidence:
	ORBIT_EVIDENCE_FEATURE="$(if $(FEATURE),$(FEATURE),env-setup)" ./scripts/collect-evidence.sh

secret-scan:
	./scripts/check-secrets.sh

devtools:
	/Applications/wechatwebdevtools.app/Contents/MacOS/cli open --project "$(ROOT)/apps/miniapp"
