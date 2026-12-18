# AgentKit

跨项目、零运行时依赖的 **全栈 AI 编码治理骨架**（适用于 **OpenCode、Antigravity、Codex、Claude Code、Trae、Grok、Cursor** 等）。

- **一句话接入与升级**：无论空仓新项目、存量代码库、旧版 `.agent/` 还是已有第三方 `.agents/`，发一句 Prompt 让 AI 助手自动识别并完成集成/升级。
- **全栈工程与纵深系统安全规范 `00–15`**：覆盖代码、日志、工程原则与 AI 防弱化断言、分层模式、迭代确认门、自动化测试、数据库、Git、部署、Token 控本、多模型协作、**前端工程与打包/RSC 安全、中间件/缓存/MQ、API 契约、全栈系统安全与纵深防御（认证轮换、多租户全链路防越权、并发原子扣减、密码学 CSPRNG、防绕过 SSRF、AI/LLM Tool 安全、审计）**，按需单篇加载，零常驻 Token 膨胀。
- **务实多模型协作**：告别脆弱的跨厂商调度生成器；靠**按角色最小上下文 + 仓库编号目录状态机 + 4 句跨工具启动短口令**实现「高推理规划 → 轻量编码 → 严谨/异模型审查 → 低成本验证」，预估降本 **45%–65%**。
- **可视化 PNG 图表化**：M/L 级迭代告别粗糙 ASCII 线框图，内置零依赖 `scripts/render-diagram.sh` 产出高清架构图、时序图、流程图并由门禁防断链。

---

## 一句话用法 Prompt（直接复制发给 AI 编码助手）

### 1. 给新项目 / 老项目一键集成或升级 AgentKit

- **本机已有 AgentKit 目录**：
  > `按 <AgentKit本地路径>/LLM-PROMPT.md 为当前项目自动集成或升级 AgentKit 骨架（自动识别新项目/存量代码库/旧骨架，涉及迁移或接管先向我确认，完成后跑通门禁）。`
- **从 Git 仓库临时拉取**：
  > `从 <AgentKit Git URL> 临时获取并按其中 LLM-PROMPT.md 为当前项目自动集成或升级 AgentKit 骨架（自动识别新项目/存量代码库/旧骨架，涉及迁移或接管先向我确认，完成后跑通门禁并清理临时目录）。`

### 2. 接入后的日常多模型迭代开工（在业务项目内使用）

> `按 .agents/workflow.md 与 .agents/collaboration.md 开始新迭代：先以 Planner 角色评估复杂度（S/M/L）并只读最小上下文——若为 S 级微改动一次性合并产出精简 spec+plan+checklist 等我 1 次确认；若为 M/L 级先产 spec.md（附 ./diagrams/*.png 业务流程图）停在确认门 ⑤ 等我拍板后再写 plan.md。`

完整四阶段交接短口令见 `.agents/collaboration.md` §3；详细执行手册见 [`LLM-PROMPT.md`](LLM-PROMPT.md)。

---

## 核心架构与使用时序

### 三层收敛架构图

![AgentKit 三层收敛架构图](docs/assets/architecture.png)

### 一句话 Prompt 集成与升级使用时序图

![AgentKit 一句话 Prompt 集成与升级使用时序图](docs/assets/usage-sequence.png)

### 多模型务实协作与全场景接入流程图

![AgentKit 多模型分层协作与全场景接入升级流程图](docs/assets/workflow.png)

### 多模型协作与三道确认门调用时序图

![AgentKit 多模型协作与确认门调用时序图](docs/assets/sequence.png)

---

## 分层设计

| 层 | 换项目还成立 | 升级是否覆盖 | 内容 |
|----|------------|------------|------|
| **core** | 是 | 随 `--upgrade` / `--force-core` 刷新 | `.agents/` 8 份执行口、`docs/rules/00–15`、全栈五模板、`scripts/verify-agent.sh`、`scripts/render-diagram.sh` |
| **overlay** | 否（项目私有） | **永不覆盖** | `.agents/{constraints,architecture,design}.md`、`verification.md §1.1` 保护区、`docs/` 索引；支持 `--profile` 预设与 `--detect-stack` 自动草案 |
| **adapters** | 按工具入口 | 仅刷新有效纯路标 | `AGENTS.md`、`CLAUDE.md`、`.grok/rules/00-<slug>-rules.md`、`.trae/rules/00-<slug>-rules.md`（≤ 1 屏纯路标，含按角色最小集路由） |
| **optional** | 按需开启 | 已启用项随 `--upgrade` 同步 | CI 文档门禁（`--with-ci`）、四视角 `code-review` skill（`--with-review-skill`）、Playwright MCP（`--with-mcp`） |

## 全栈通用细则（`docs/rules/00–15`，按需单篇打开）

| 编号 | 主题 | 说明 |
|------|------|------|
| `00`–`02` | 如何读 · 代码规范 · 日志规范 | 基础执行口径、阈值与脱敏红线 |
| `03`–`04` | 软件工程原则 · 分层与设计模式 | SOLID、并发幂等、AI 禁弱化断言红线；Web / CLI·SDK / Monorepo 单向拓扑 |
| `05`–`06` | 需求与 Bug 迭代 · 自动化测试 | 确认门（高敏禁走 S 级）、S/M/L 分档、存量豁免与增量纳管、越权负向测试与真实报告红线 |
| `07` | 数据库设计规范 | 连接池、防 N+1、分页、在线 DDL、软删唯一键、读写分离（无库豁免） |
| `08`–`09` | Git 规范 · 部署与发包 | 三分支模型、`chore(agent-kit)` 骨架提交豁免、`git worktree` 并行、优雅停机与发包 |
| `10`–`11` | 上下文与 Tokens 控本 · 多模型协作 | 分阶段最小上下文、文档接力短口令 + 五工具（OpenCode/AGY/Codex/Claude/Trae）Subagent 速查样例 |
| `12` | 前端工程与打包安全规范 | 组件/状态分层、唯一 HTTP 客户端、SSR 一致性、性能/CWV、XSS/伪协议、`NEXT_PUBLIC_` 与 RSC 防泄密（零 UI 豁免） |
| `13` | 中间件、缓存、消息队列与外部集成 | Redis TTL+抖动防三击、MQ 幂等/DLQ/Outbox、分布式锁/Cron、Webhook 验签、上传魔数（无中间件豁免） |
| `14` | API 契约与接口安全基线 | REST/RPC 契约、UTC 时间与整数/Decimal 金额精度、流式导入导出、接口级 OWASP 基线 |
| `15` | 全栈系统安全与纵深防御 | 认证令牌轮换吊销、DTO 防批量赋值、多租户全链路隔离、原子扣减防并发双花、CSPRNG/常量时间验签、防 DNS Rebinding SSRF、LLM Tool/RAG 安全、不可篡改审计 |
| `custom` | 项目自定义扩展细则（`docs/rules/custom/`） | **Overlay 永不覆盖**；按需加载，优先级高于 `01–15` 同名特例，门禁校验非空、无占位与索引登记 |

### 项目如何扩展自己的规则（三级扩展，升级永不覆盖）

1. **短红线 / 架构地图 / 视觉 Token**（常驻必读）→ 写进 `.agents/constraints.md`、`architecture.md`、`design.md`。
2. **项目专题规范或对 `01–15` 的特例覆盖**（按需打开，不涨常驻 Token）→ 写进 `docs/rules/custom/<slug>.md` 并登记到 `docs/rules/custom/README.md`（**切勿直接修改 `docs/rules/00–15` Core 文件**）。生效优先级：`.agents/constraints.md` > `docs/rules/custom/*` > `.agents/rules.md` & `docs/rules/01–15`。
3. **可复用多步骤 SOP**（如发版检查、新建微服务）→ 写进 `.agents/skills/<name>/SKILL.md`（各工具原生发现）。

---

## CLI 速查（手动执行同样极简）

> 运行环境：POSIX `bash` + 系统自带 `python3`（零第三方运行时依赖，支持 macOS / Linux / WSL / Git Bash）。

`--name` 与 `--slug` 均支持缺省自动推断（从既有 `AGENTS.md` / `00-*-rules.md` / `package.json` / `pyproject.toml` / `go.mod` / `Cargo.toml` / 目录名推导）。

### 1. 新项目场景化初始化
```bash
# 可选 --profile: auto | web-fullstack | backend-api | frontend | cli-lib | monorepo
bash /path/to/AgentKit/install-agent-kit.sh --root /path/to/new-app --profile web-fullstack --with-ci --with-review-skill
```

### 2. 存量已有代码库自动探测接入
```bash
# 只读识别语言/框架/DB/中间件/UI/测试命令，生成 overlay 草案（绝不覆盖人工 overlay，历史提交免补旧 FEAT）
bash /path/to/AgentKit/install-agent-kit.sh --root /path/to/existing-app --detect-stack --with-ci --with-review-skill
```

### 3. 旧骨架 / 已有 `.agents/` 一键无损升级
```bash
# ① 先预览差异（零写入）
bash /path/to/AgentKit/install-agent-kit.sh --root /path/to/app --upgrade --dry-run

# ② 旧版 1.2/1.3 仓一键升级（自动保留全部 overlay 与 verification.md §1.1 本地命令）
bash /path/to/AgentKit/install-agent-kit.sh --root /path/to/app --upgrade

# ③ 若是 1.0/1.1 使用旧 .agent/ 目录：安全迁移并备份至 .agent.bak.<ts>
bash /path/to/AgentKit/install-agent-kit.sh --root /path/to/app --upgrade --migrate-dot-agent

# ④ 若已有第三方/自建 .agents/（无受控标记同名文件）：先备份至 .agents/.backup-<ts>/ 再接管，第三方子目录原样不动
bash /path/to/AgentKit/install-agent-kit.sh --root /path/to/app --upgrade --adopt-agents
```

### 完整参数表

| 参数 | 含义 |
|------|------|
| `--root PATH` | 目标项目根目录，默认 `.` |
| `--name TEXT` | 产品显示名（缺省自动推断） |
| `--slug SLUG` | 小写短横线短名，用于 `00-<slug>-rules.md`（缺省自动推断） |
| `--upgrade` | 一键升级（隐含 `--force-core`，保留 overlay 与 `verification.md §1.1`，自动刷新已启用 CI/skill） |
| `--force-core` | 覆盖 core 与有效路标 adapters（保留 `verification.md §1.1`） |
| `--dry-run` | 仅预览操作计划与版本变化，不写入磁盘 |
| `--migrate-dot-agent` | 安全迁移旧 `1.0/1.1` 的 `.agent/` 至 `.agents/`（隐含 `--force-core`，自动备份旧目录并修正含 MCP 的 `.grok/config.toml` 路径） |
| `--adopt-agents` | 接入已有手写指针或第三方 `.agents/` 前先将冲突文件备份至 `.agents/.backup-<ts>/`（隐含 `--force-core`） |
| `--detect-stack` / `--no-detect-stack` | 强制开启或关闭存量代码库只读技术栈/命令探测 |
| `--profile PRESET` | 新项目场景预设：`auto` \| `web-fullstack` \| `backend-api` \| `frontend` \| `cli-lib` \| `monorepo` |
| `--with-mcp` + `--mcp-cli RELPATH` | 写入 `.mcp.json` 与 Grok MCP 配置 |
| `--with-ci` | 写入 `.github/workflows/agent-docs.yml` 文档门禁 CI |
| `--with-review-skill` | 安装通用四视角 `code-review` skill 至 `.agents/skills/code-review/` |

## 常用目标仓脚本

```bash
# 文档、全栈与纵深安全细则 00–15、review-report 占位、./diagrams/*.png 断链与文档明文密钥拦截门禁
bash scripts/verify-agent.sh

# 将 HTML / SVG / Mermaid / Graphviz 设计图渲染为 2x 高清 PNG（优先本机 Chrome headless）
bash scripts/render-diagram.sh --input /tmp/arch.html --output docs/features/FEAT-001-xxx/diagrams/architecture.png
```
