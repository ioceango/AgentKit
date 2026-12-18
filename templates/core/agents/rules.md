<!-- agent-kit-core: {{KIT_VERSION}} -->
# .agents/rules.md — 工程规范硬约束（执行口）

> 产品边界在 `constraints.md`，模块落点在 `architecture.md`。
> **细则全文**在 `docs/rules/00`–`15`（与业务无关，按任务命中单篇打开）。冲突时改细则、不改本文件的阈值与指向。

## 0. 细则索引（按需打开，不要整组贴进指针）

| 编号 | 文件 | 覆盖域 |
|------|------|--------|
| 00 | `docs/rules/00-how-to-read.md` | 如何读 |
| 01 | `docs/rules/01-code-standards.md` | 代码规范 |
| 02 | `docs/rules/02-logging.md` | 日志 |
| 03 | `docs/rules/03-engineering-principles.md` | 软件工程原则（含并发幂等、AI 反模式红线） |
| 04 | `docs/rules/04-layering-and-patterns.md` | 分层与设计模式（Web / CLI·SDK / Monorepo） |
| 05 | `docs/rules/05-iteration.md` | 需求与 Bug 迭代（含存量豁免与复杂度分档） |
| 06 | `docs/rules/06-automated-testing.md` | 自动化测试 |
| 07 | `docs/rules/07-database.md` | 数据库（连接池、防 N+1、在线 DDL、无库豁免） |
| 08 | `docs/rules/08-git.md` | Git（三分支、骨架提交豁免、`worktree`） |
| 09 | `docs/rules/09-deployment.md` | 部署与发包 |
| 10 | `docs/rules/10-context-and-tokens.md` | 上下文与 tokens 控本 |
| 11 | `docs/rules/11-multi-model-collaboration.md` | 多模型协作（文档接力与五工具速查） |
| 12 | `docs/rules/12-frontend-engineering.md` | 前端工程（状态分层、请求、性能、XSS/CSRF） |
| 13 | `docs/rules/13-middleware-and-integration.md` | 中间件与外部集成（缓存、MQ、定时锁、Webhook、上传） |
| 14 | `docs/rules/14-api-and-security.md` | API 契约与接口安全基线（时间/金额精度、幂等键、基础 OWASP） |
| 15 | `docs/rules/15-system-security.md` | 全栈系统安全与纵深防御（认证会话、多租户防越权、密码学、防绕过 SSRF、LLM 安全、审计） |
| custom | `docs/rules/custom/README.md` | **项目自定义扩展细则**（Overlay 永不覆盖，按需打开，优先级高于 `01–15` 同名特例） |

> 覆盖优先级：`.agents/constraints.md` > `docs/rules/custom/*` > `.agents/rules.md` & `docs/rules/01–15`。禁止直接改 `00–15` Core 文件。

## 1. 量化阈值（超出必须拆分或书面豁免）

| 项 | 上限 |
|----|------|
| 函数 | 50 行 |
| UI 组件 | 250 行 |
| 单文件 | 400 行 |
| 嵌套层级 | 3 层 |
| 函数参数 | 5 个 |
| 重复代码 | ≥ 8 行必须抽取 |

禁止靠压行达标；禁止通过弱化/删除测试断言来凑通过。分层方向、失败分类、日志脱敏、确认门与全栈专项分别见 `docs/rules/01–15` 与 `workflow.md`。
