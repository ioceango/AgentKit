# AGENTS.md — 入口指针（规约正文不在本文件）

> 本文件是 **OpenCode、Antigravity、Codex、Grok build / Grok CLI、DeepSeek harness (dsh)、Cursor、Trae、Jules、Copilot** 等
> 遵循通用 `AGENTS.md` 约定的 AI 编码工具在本仓库的入口。
>
> **规约正文全部位于 `.agents/`，本文件只指路、不抄写条款。**
> 发生任何冲突，一律以 `.agents/` 为准。产品名：**{{PROJECT_NAME}}**。

## 必读清单（按场景加载，禁止盲目全读浪费 Token）

| 顺序 | 文件 | 作用 |
|------|------|------|
| 1 | `.agents/README.md` | 单一事实源、工具入口、skills/MCP |
| 2 | `.agents/workflow.md` | 迭代流程与用户确认门（何时才允许改代码） |
| 3 | `.agents/constraints.md` | 能力边界与红线 |
| 4 | `.agents/rules.md` | 工程规范硬约束（代码怎么写） |
| 5 | `.agents/architecture.md` | 系统架构与模块职责（改哪里） |
| 6 | `.agents/verification.md` | 验证命令、顺序与完成定义（何时算做完） |
| 7 | `.agents/design.md` | 视觉设计 |
| 8 | `.agents/collaboration.md` | 多模型协作与分阶段最小上下文（多会话/多模型必读） |

- **加载路由**：单模型独立处理任务时按需读 1–7；**分阶段/多角色/子 Agent 会话**须先读 `.agents/collaboration.md` §2，**仅加载本角色最小必读集**，禁止全量读完 1–8 与无关细则。
- 细则展开见 `docs/rules/00–15`（索引 `docs/README.md`），按任务命中单篇打开。技能包权威目录：`.agents/skills/`。MCP（按需）：`.mcp.json`（Claude/Cursor 等）、`.grok/config.toml`（Grok），其余工具按官方配置挂载。

## 验证入口

```bash
bash scripts/verify-agent.sh
```

## 维护规则

- 规约变更只改 `.agents/`；本文件与 `CLAUDE.md`、`.grok/rules/*.md`、`.trae/rules/*.md` 均为纯路标，禁止在其中新增、改写或扩写规则条款。
