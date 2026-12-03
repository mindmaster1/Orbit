# Orbit

Orbit 是一个面向个人日程规划的微信小程序产品，核心围绕**时间线式日程**、**周期打卡**、**日/周/月汇总**演进，并预留 **AI 智能体**扩展能力。

当前处于**工程环境搭建完成阶段**，业务需求尚未开始。所有产品功能将严格遵循 Spec Kit（`spec → clarify → plan → tasks → implement`）与可验收证据门禁逐步交付。

---

## 系统架构

Orbit 采用 **Monorepo + 模块化单体（Modular Monolith）** 架构：前期以单进程 Spring Boot 降低本地开发与 CI 成本，同时通过 Spring Modulith 在编译和测试期强制约束模块边界与事件契约，为后续按需拆分微服务保留清晰切面（详见 [ADR 0001](docs/architecture/0001-modular-monolith.md)）。

```mermaid
flowchart LR
  subgraph Miniapp["微信小程序端 (apps/miniapp)"]
    Taro["Taro 4.3 + React 18 + TS"]
  end

  subgraph Server["后端模块化单体 (apps/server · Spring Boot 4.1 + Modulith 2.1)"]
    Auth["auth\n认证/微信登录"]
    Schedule["schedule\n时间线日程"]
    Checkin["checkin\n周期打卡"]
    Report["report\n日/周/月汇总"]
    AI["ai (预留)\n智能体能力"]
    Common["common\n共享内核 (OPEN)"]

    Auth --> Common
    Schedule --> Common
    Checkin --> Schedule
    Checkin --> Common
    Report --> Schedule
    Report --> Checkin
    Report --> AI
    Report --> Common
    AI --> Common
  end

  subgraph DB["MySQL 8.4 (Flyway 前向迁移)"]
    DevDB[("orbit\n本地开发库")]
    TestDB[("orbit_test\n自动化测试库")]
  end

  Taro -- "REST /api/v1" --> Server
  Server --> DevDB
  Server -. "mvnw verify" .-> TestDB
```

---

## 技术栈

### 技术栈总览

| 分层 | 核心技术与版本 | 说明 |
|---|---|---|
| **微信小程序端** (`apps/miniapp`) | Taro `4.3.3`、React `18`、TypeScript `5.4.5` | 目标平台 `weapp`；开启 `noImplicitAny`、`strictNullChecks` 与 `moduleResolution: bundler` |
| **前端样式与构建** | Sass `1.75+`、PostCSS `8.5+`、Webpack `5.91`、Babel `7` | 使用 `@tarojs/webpack5-runner` 构建，产物输出至 `apps/miniapp/dist/` |
| **前端包管理与规范** | Node.js `22`、pnpm `12`、ESLint `8.57`、Stylelint `16.4` | 通过 `pnpm-workspace.yaml` 管理安全依赖覆盖；`pnpm check` 串联 `tsc` + `eslint` + `stylelint` |
| **后端运行时与框架** (`apps/server`) | Java `21`、Spring Boot `4.1.3`、Spring Modulith `2.1.1` | 包含 WebMVC、Validation、Actuator 及 Modulith Core / JPA / Observability / Test |
| **数据访问与迁移** | Spring Data JPA、Flyway（`flyway-mysql`）、MySQL Connector/J | `open-in-view: false`、`ddl-auto: validate`；Flyway 仅允许前向迁移 |
| **后端构建与质量门禁** | Maven `3.9+`（Wrapper `./mvnw`）、JaCoCo `0.8.12`、SpotBugs `4.8.6.6` | `mvnw verify` 强制执行模块边界测试与 JaCoCo 行覆盖率门禁（>= 60%）；SpotBugs 执行静态分析 |
| **数据库与基础设施** | MySQL `8.4 LTS`、Docker Compose（可选） | 本地用户级 MySQL（`scripts/db/`）或 `infra/docker-compose.yml` 二选一；开发库 `orbit` 与测试库 `orbit_test` 隔离 |
| **CI/CD 与安全扫描** | GitHub Actions、Trivy `v0.36.0`、自定义密钥扫描脚本 | 4 条独立流水线：`guard`、`backend`、`miniapp`、`quality`（SpotBugs + Trivy HIGH/CRITICAL 漏洞门禁） |
| **工程协作与规格驱动** | Spec Kit（`.specify/`）、Claude Code（`.claude/`）、Makefile | 规格先行工作流 + 领域技能/Agent + 自动化证据采集（`docs/evidence/`） |

### 关键架构约束

| 维度 | 约定与强制门禁 |
|---|---|
| **模块边界** | 跨模块仅允许通过公开 `api/` 类型或 Spring Modulith 应用事件通信，禁止引用其他模块的 `internal/` 包；由 `ModularityTests` 在每次构建中强制校验 |
| **数据库与迁移** | 本地开发库 `orbit` 与测试库 `orbit_test` 物理隔离；Flyway 严禁修改已应用脚本，`V1–V3` 为基础与 Modulith 事件表，业务表从 `V4` 开始 |
| **时区与时间** | 数据库连接与持久化统一使用 **UTC**（`serverTimezone=UTC` + `hibernate.jdbc.time_zone=UTC`）；日程与打卡的日期语义在业务层显式使用 `Asia/Shanghai` |
| **微信个人主体** | 不依赖手机号快捷登录、企业支付或长期订阅消息；AppID 为配置项（当前 `wx64f26c01d554b32c`），AppSecret 仅存后端环境变量，严禁入库或暴露到小程序端 |
| **代码注释与中文规范** | 整个项目在代码编写与输出过程中，必须在相关类/方法、关键逻辑块及必要的代码行上添加清晰注释；除代码标识符与专有技术术语外，注释及其他非代码说明文字优先使用中文，便于后续维护与扩展 |

---

## 项目目录结构

```text
orbit/
├── apps/
│   ├── server/                                # 后端模块化单体 (Java 21 + Spring Boot 4.1.3 + Modulith 2.1.1)
│   │   ├── .mvn/wrapper/                      # Maven Wrapper 版本配置
│   │   ├── pom.xml                            # Maven 依赖、Modulith BOM、JaCoCo & SpotBugs 插件配置
│   │   ├── mvnw / mvnw.cmd                    # Maven Wrapper（统一构建入口）
│   │   └── src/
│   │       ├── main/java/com/orbit/
│   │       │   ├── OrbitServerApplication.java
│   │       │   ├── auth/                      # 认证与微信登录模块 (-> common)
│   │       │   ├── schedule/                  # 时间线日程模块 (-> common)
│   │       │   ├── checkin/                   # 周期打卡模块 (-> schedule, common)
│   │       │   ├── report/                    # 汇总报表模块 (-> schedule, checkin, ai, common)
│   │       │   ├── ai/                        # AI 智能体预留模块 (-> common)
│   │       │   └── common/                    # 共享内核 (OPEN 模块)
│   │       ├── main/resources/
│   │       │   ├── application.yml            # 应用默认配置（UTC 时区、JPA validate、Actuator）
│   │       │   └── db/migration/              # Flyway 前向迁移脚本
│   │       │       ├── V1__bootstrap.sql
│   │       │       ├── V2__modulith_event_publication.sql
│   │       │       └── V3__modulith_uuid_binary.sql
│   │       └── test/
│   │           ├── java/com/orbit/
│   │           │   ├── ModularityTests.java   # Spring Modulith 模块边界校验
│   │           │   └── OrbitServerApplicationTests.java
│   │           └── resources/application.yml  # 测试专用配置（独立连接 orbit_test）
│   └── miniapp/                               # 微信小程序端 (Taro 4.3.3 + React 18 + TypeScript 5.4)
│       ├── config/                            # Taro 构建配置 (index.ts / dev.ts / prod.ts)
│       ├── src/                               # 小程序源码
│       │   ├── app.ts / app.config.ts / app.scss
│       │   ├── index.html
│       │   └── pages/index/                   # 首页骨架 (index.tsx / index.scss / index.config.ts)
│       ├── types/                             # 全局 TypeScript 类型声明 (global.d.ts)
│       ├── project.config.json                # 微信开发者工具共享配置 (miniprogramRoot: dist/)
│       ├── package.json / pnpm-lock.yaml      # 前端依赖与脚本 (typecheck / lint / stylelint / check / build:weapp)
│       ├── pnpm-workspace.yaml                # pnpm 安全依赖覆盖 (overrides) 与构建白名单 (allowBuilds)
│       ├── babel.config.js / tsconfig.json / .eslintrc / stylelint.config.mjs
│       └── dist/                              # 构建产物（gitignored，供微信开发者工具加载）
├── docs/                                      # 项目文档与可验收证据
│   ├── prd/                                   # 产品需求文档（后续）
│   ├── architecture/                          # 架构决策记录 (0001-modular-monolith.md 等)
│   ├── api/                                   # OpenAPI 契约（后续）
│   ├── workflow/                              # 交付流程 (delivery.md) 与工具链说明 (tooling.md)
│   ├── runbooks/                              # 本地开发与排障手册 (local-dev.md)
│   └── evidence/                              # 按 <feature>/<YYYY-MM-DD> 归档的命令日志与 manifest.md
├── specs/                                     # Spec Kit 需求目录 (specs/<feature>/{spec,plan,tasks}.md)
├── .specify/                                  # Spec Kit 引擎：模板、脚本、工作流与项目宪法 (constitution.md)
├── .claude/                                   # AI 工程协作配置
│   ├── skills/                                # 9 个 speckit-* 技能 + 4 个 orbit-* 领域约束技能
│   ├── agents/                                # 6 个角色 agent (backend/miniapp/qa/quality/security/release)
│   ├── commands/                              # 快捷命令 (orbit-feature / orbit-verify / orbit-release)
│   └── settings.json                          # 项目级插件配置 (Superpowers)
├── scripts/                                   # 本地自动化脚本
│   ├── db/                                    # 用户级本地 MySQL 管理 (env/install/start/stop/status)
│   ├── check-backend-health.sh                # 启动打包 JAR 并校验 /actuator/health
│   ├── check-secrets.sh                       # 密钥与敏感模式扫描（本地 + CI guard 共用）
│   └── collect-evidence.sh                    # 自动采集全套验证日志到 docs/evidence/<feature>/<date>/
├── infra/
│   └── docker-compose.yml                     # 可选 Docker MySQL 8.4（与本地原生 MySQL 二选一）
├── .github/
│   ├── workflows/
│   │   ├── guard.yml                          # 密钥扫描门禁（所有 push / PR 触发）
│   │   ├── backend.yml                        # 后端 MySQL 8.4 + mvnw verify + JaCoCo 覆盖率（master push / PR 触发）
│   │   ├── miniapp.yml                        # 小程序静态检查 + weapp 构建（master push / PR 触发）
│   │   └── quality.yml                        # 质量与安全门禁：SpotBugs 静态分析 + Trivy 漏洞扫描（master push / PR 触发）
│   └── pull_request_template.md               # PR 规范追溯与证据清单模板
├── Makefile                                   # 统一研发与验证入口
├── CLAUDE.md                                  # AI 协作红线与项目速查规则
├── .env.example                               # 本地环境变量模板（绝不含真实密钥）
├── .editorconfig / .gitattributes / .gitignore
├── LICENSE                                    # 开源许可协议
└── CHANGELOG.md                               # 版本变更记录
```

### 顶层目录职责速查

| 目录 | 定位与职责 |
|---|---|
| `apps/server` | 后端模块化单体服务，按业务域划分为 `auth`、`schedule`、`checkin`、`report`、`ai`、`common` 六个 Spring Modulith 模块 |
| `apps/miniapp` | 微信小程序端工程，基于 Taro + React + TypeScript，构建产物输出至 `dist/` 供微信开发者工具调试 |
| `docs/` | 架构决策（ADR）、交付规范、本地排障手册及自动化生成的验收证据（`docs/evidence/`） |
| `specs/` & `.specify/` | Spec Kit 规格文档与引擎配置，管理项目宪法、规格模板与自动化脚本 |
| `scripts/` & `infra/` | 本地 MySQL 生命周期管理、健康检查、密钥扫描、证据采集脚本与可选 Docker 编排 |
| `.github/` | 持续集成流水线（4 条独立 workflow）与 PR 审查模板 |
| `.claude/` | 面向 AI 协作的技能（skills）、角色代理（agents）与快捷命令（commands） |

---

## 前置条件

- macOS（Apple Silicon），Xcode Command Line Tools
- JDK 21、Maven 3.9+、Node 22、pnpm 12
- 本地 MySQL 8.4（用户目录安装，见 [scripts/db/install.sh](scripts/db/install.sh)）
- 微信开发者工具（用于本地渲染与真机预览）

详细版本与离线/非 `sudo` 安装说明见 [docs/workflow/tooling.md](docs/workflow/tooling.md)，本地排障见 [docs/runbooks/local-dev.md](docs/runbooks/local-dev.md)。

---

## 常用命令

所有常用操作统一收敛在 [Makefile](Makefile) 中：

```bash
# 环境与数据库
make env                              # 打印工具链版本
make db-install                       # 首次安装并初始化本地 MySQL（创建 orbit + orbit_test）
make db-start                         # 启动本地 MySQL
make db-status                        # 检查 MySQL 健康状态与数据库列表
make db-stop                          # 停止本地 MySQL

# 后端
make backend-test                     # 运行后端测试（连接 orbit_test）
make backend-verify                   # 后端测试 + Spring Boot 打包
make backend-health                   # 启动打包 JAR 并校验 /actuator/health
make backend-run                      # 本地启动后端服务（默认端口 8080，连接 orbit）

# 前端小程序
make frontend-install                 # 按 lockfile 安装前端依赖
make frontend-check                   # 前端静态检查（tsc --noEmit + eslint + stylelint）
make frontend-build                   # 构建微信小程序产物到 apps/miniapp/dist/
make frontend-dev                     # 监听模式构建小程序
make devtools                         # 在微信开发者工具中打开 apps/miniapp

# 门禁与证据
make verify                           # 完整门禁：db-status + backend-verify + frontend-check + frontend-build
make secret-scan                      # 扫描仓库中的敏感密钥模式
make evidence                         # 生成 env-setup 证据日志到 docs/evidence/env-setup/<date>/
make evidence FEATURE=<slug>          # 按 feature 生成证据日志到 docs/evidence/<slug>/<date>/
```

> 本地环境变量模板见 [.env.example](.env.example)。真实 `.env`、`WECHAT_APP_SECRET`、`project.private.config.json` 与 `.claude/settings.local.json` 均已被 `.gitignore` 忽略，严禁提交。

---

## 研发与交付工作流

项目遵循 [constitution.md](.specify/memory/constitution.md) 与 [delivery.md](docs/workflow/delivery.md) 定义的阶段门禁：

1. **规格先行（Spec Kit）**：通过 `/speckit-specify` → `/speckit-clarify` → `/speckit-plan` → `/speckit-tasks` → `/speckit-analyze` 产出一套一致的规格文档后，再执行 `/speckit-implement`。
2. **工程纪律（Superpowers + Orbit Skills）**：Superpowers 负责 TDD、调试、代码审查与完成前验证；`.claude/skills/orbit-*` 负责 Spring Modulith、微信小程序个人主体与证据规范。
3. **证据驱动验收**：所有测试、构建、健康检查与审查结论均落盘至 `docs/evidence/<feature>/<YYYY-MM-DD>/manifest.md`，未运行的检查显式标注 `not run` / `blocked`。
4. **本地与 CI 对齐**：PR 合并前需保证 `make verify`、`make secret-scan` 与 GitHub Actions（`guard` / `backend` / `miniapp` / `quality`）全绿。

---

## 当前状态

- **已完成**：工具链搭建、Spec Kit 与 Superpowers 集成、后端模块化单体骨架（6 模块 + Flyway V1–V3 + UTC 时区 + `orbit_test` 测试库隔离 + JaCoCo 覆盖率与 SpotBugs 静态分析）、前端 Taro 骨架与静态检查门禁（`typecheck` / `eslint` / `stylelint` / `build:weapp`）、增强版密钥扫描脚本、GitHub 远端接入与四条独立 CI 流水线（`guard` / `backend` / `miniapp` / `quality`）、本地 `make verify` 与 `make secret-scan` 全绿。
- **待完成 / 阻塞**：
  - 将基础骨架分支（`feature_orbit_base`）通过 PR 合入默认主干 `master`，并留存四条 CI 流水线的首次绿灯运行记录。
  - 微信开发者工具渲染冒烟：需在本机 IDE 登录后开启 CLI 服务端口并验证页面渲染。

---

## 版本

当前版本：`0.1.0-SNAPSHOT`，变更记录见 [CHANGELOG.md](CHANGELOG.md)。
