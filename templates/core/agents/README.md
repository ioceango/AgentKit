<!-- agent-kit-core: {{KIT_VERSION}} -->
# .agents/ — 跨 AI 编码工具统一规约（单一事实源）

> 本目录是本仓库对**所有外部 AI 编码工具**生效的强制规约集合。
> OpenCode、Antigravity、Codex、Claude Code、Trae、Grok build / Grok CLI、DeepSeek harness (dsh)、Cursor 等在本仓库工作时，
> 必须以本目录内容为唯一执行依据。
> **任何冲突，一律以 `.agents/` 为准。**

产品名：**{{PROJECT_NAME}}**。产品红线写在 `constraints.md`，本文件只说明怎么读规约、指针和 skills。

## 1. 阅读顺序与按角色加载

| 顺序 | 文件 | 内容 |
|------|------|------|
| 1 | `.agents/README.md`（本文件） | 单一事实源声明、工具入口映射 |
| 2 | `.agents/workflow.md` | 迭代流程与用户确认门（何时才允许改代码） |
| 3 | `.agents/constraints.md` | 能力边界与红线（不能做什么） |
| 4 | `.agents/rules.md` | 工程规范硬约束（怎么写） |
| 5 | `.agents/architecture.md` | 系统架构与模块职责（改哪里） |
| 6 | `.agents/verification.md` | 验证命令、顺序与完成定义（何时算做完） |
| 7 | `.agents/design.md` | 视觉设计（非安全红线） |
| 8 | `.agents/collaboration.md` | 多模型协作：角色分工、最小上下文、阶段短口令与交接协议 |

八份按场景加载：单模型独立改动读 1–7；分阶段切换模型或多会话/子 Agent 协作时**必须**先读 `collaboration.md` 并仅按其 §2 最小集加载。
与业务无关的全栈工业化细则在 `docs/rules/00`–`15`（代码、日志、工程原则、分层与模式、迭代、测试、数据库、Git、部署、上下文/tokens、多模型协作、前端工程、中间件与外部集成、API 契约、全栈系统安全与纵深防御）。**按任务命中单篇打开，禁止整组贴进指针。** 产品与技术栈落点只写 overlay：`constraints.md` / `architecture.md` / `design.md`。

## 2. 单一事实源声明

- 规约正文**只写在 `.agents/`**。
- 根 `AGENTS.md`、`CLAUDE.md`、`.grok/rules/*.md`、`.trae/rules/*.md` 一律为**纯路标**：只保留「这是谁的入口 + 指向 `.agents/` 的加载清单 + 验证命令」。**禁止**在指针里复制红线条目或其他条款。
- **禁止**在指针文件中新增、改写、扩写任何规则。发现指针与 `.agents/` 不一致时，以 `.agents/` 为准并修正指针。
- 规约变更只允许改 `.agents/` 下对应文件。
- `docs/rules/` 是给人与模型按需打开的细则展开；与 `.agents/` 冲突时**改细则、不改执行口径**。

## 3. 工具入口映射

| 工具 | 官方入口机制 | Skills 发现 | 本仓库生效路径 |
|------|-------------|------------|---------------|
| OpenCode (V2) | 根 `AGENTS.md` | 原生扫描 `.agents/skills/` | 指针 → `.agents/`（可选 `.opencode/agents/` 见细则 11） |
| Antigravity | 根 `AGENTS.md` / `GEMINI.md` / `.agents/rules/` | 原生扫描 `.agents/skills/` | 指针 → `.agents/`；Artifacts 按 `collaboration.md` §5 落地 |
| Codex | 根 `AGENTS.md`（保持精简防触体积上限） | 原生扫描 `.agents/skills/` | 指针 → `.agents/`（可选 `.codex/agents/*.toml` 见细则 11） |
| Claude Code | `CLAUDE.md` | `.agents/skills/` 或软链 | 指针 → `.agents/`（可选 `.claude/agents/*.md` 见细则 11） |
| Trae | 根 `AGENTS.md` 与 `.trae/rules/` | 原生扫描 `.agents/skills/` | 两处指针 → `.agents/`；分会话切模型 + `handoff` 接力 |
| Grok build / Grok CLI | 根 `AGENTS.md` 与 `<repo>/.grok/rules/*.md` | `.grok/config.toml` `[skills].paths` | 两处指针 → `.agents/`；保留 `.grok/rules/` |
| DeepSeek / Cursor / Copilot 等 | 通用 `AGENTS.md` | 按工具机制挂载 `.agents/skills/` | 指针 → `.agents/`，不臆造未核实专有目录 |

新增工具：查官方入口文件名 → 加一份最短指针 → 列入 `scripts/verify-agent.sh` 的指针检查。

## 4. Skills 与 MCP

- **Skills 权威目录**：`.agents/skills/<name>/SKILL.md`。禁止在 `.grok/skills/`、`.claude/skills/`、`.cursor/skills/` 复制正文。
- **MCP**：可选根 `.mcp.json`（适用于 Claude Code / Cursor 等兼容工具）；Grok 见 `.grok/config.toml` `[mcp_servers.*]`；OpenCode (`opencode.jsonc`) / Codex (`.codex/config.toml`) 等按各自官方配置挂载。密钥只用环境变量。

## 5. 自检

```bash
bash scripts/verify-agent.sh
```
