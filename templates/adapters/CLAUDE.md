# CLAUDE.md — 入口指针（规约正文不在本文件）

> 本文件是 **Claude Code / Claude 系工具** 在本仓库的入口。
>
> **规约正文全部位于 `.agents/`，本文件只指路、不抄写条款。**
> 发生任何冲突，一律以 `.agents/` 为准。产品名：**{{PROJECT_NAME}}**。

## 必读清单（按场景加载，禁止盲目全读浪费 Token）

1. `.agents/README.md` — 单一事实源声明、工具入口映射、skills/MCP
2. `.agents/workflow.md` — 迭代流程与用户确认门（何时才允许改代码）
3. `.agents/constraints.md` — 能力边界与红线
4. `.agents/rules.md` — 工程规范硬约束（代码怎么写）
5. `.agents/architecture.md` — 系统架构与模块职责（改哪里）
6. `.agents/verification.md` — 验证命令、顺序与完成定义（何时算做完）
7. `.agents/design.md` — 视觉设计
8. `.agents/collaboration.md` — 多模型协作与分阶段最小上下文（多会话/子 Agent 必读）

- **加载路由**：单模型独立任务读 1–7；**分阶段/多角色/子 Agent 会话仅按 `.agents/collaboration.md` §2 读取本角色最小必读集**，不读无关细则。
- 细则展开见 `docs/rules/00–15`（按需单篇打开）。技能包权威目录：`.agents/skills/`。

## 验证入口

```bash
bash scripts/verify-agent.sh
```

## 维护规则

规约变更只改 `.agents/`；本文件为纯路标，禁止在其中新增、改写或扩写规则条款。
