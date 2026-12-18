# .agents/constraints.md — 能力边界与红线

> 本文件规定「不能做什么」。违反任一条即为不合格交付。
> 产品名：**AgentKit**。
> 本文件由项目维护；套件升级不会覆盖已有内容。

## 1. 产品与禁改

- 产品名：**AgentKit**（跨项目 AI 编码治理骨架与安装套件）
- 禁改与保护边界：
  - **禁止**把来源业务产品的业务逻辑、密钥、特定云厂商/数据库红线带入 `templates/` 通用模板。
  - **禁止**破坏「`overlay` 永不覆盖」铁律：`install-agent-kit.sh` 在目标仓已有 `.agents/constraints.md` / `architecture.md` / `design.md` 时不得覆盖。
  - **禁止**在工具入口指针（`AGENTS.md`、`CLAUDE.md`、`.grok/rules/*.md`、`.trae/rules/*.md` 及 `templates/adapters/*`）中复制红线条款或添加 `## 关键红线摘要`。
  - **禁止**为未核实官方标准的 AI 工具臆造专有目录或配置字段。

## 2. 模板与本仓治理边界

AgentKit 本身既是「被分发套件（`templates/` + `install-agent-kit.sh`）」，也是「使用该骨架的仓库（根 `.agents/` + `docs/` + `scripts/`）」：

- 改动**分发给其他项目的通用能力**时，改 `templates/` 与 `install-agent-kit.sh`，并按需同步本仓已安装的 `.agents/` / `docs/rules/` / `scripts/`。
- 改动**仅适用于 AgentKit 自身的约束与架构**时，只改本仓 `.agents/constraints.md`、`architecture.md`、`design.md` 与 `verification.md` §1.1，**禁止**反向污染 `templates/overlay/` 占位模板。
- 运行时零外部依赖约束：`install-agent-kit.sh` 与 `verify-agent.sh` 仅允许依赖 POSIX `bash`、常见 coreutils 与系统自带 `python3`，禁止引入需 `npm/pip` 安装的第三方运行时依赖。
- 模板占位符仅允许使用已声明变量：`{{PROJECT_NAME}}`、`{{PROJECT_SLUG}}`、`{{KIT_VERSION}}`、`{{MCP_CLI}}`（新增占位符必须同步 `install-agent-kit.sh` 的 `subst` 与校验）。

## 3. 配置与版本

- 版本号单一事实源为仓库根 `VERSION`，变更时同步 `CHANGELOG.md`。
- 禁止在 `templates/core/` 中硬编码特定厂商私有模型版本号、API Key 或本机绝对路径。
- `bash` 脚本必须开启 `set -euo pipefail`，变量紧跟中文全角标点时必须使用 `${var}` 花括号写法，避免 UTF-8 locale 下触发 `unbound variable` 崩溃。

## 4. 日志与脱敏

脚本输出、文档与测试报告**禁止**记录：密钥、token、个人隐私、未脱敏的外部接口凭证或大段业务正文。

## 5. 先问再做

- 破坏性目录/文件名变更（如 `.agent/` → `.agents/`）或修改已公开 CLI 参数含义。
- 新增默认必检项导致旧版已安装仓库升级后门禁直接失败。
- 新增 `templates/` 顶级分层目录或修改 `install-agent-kit.sh` 的默认安装行为。
- 需求存在两种以上合理解释时。
