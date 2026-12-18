# Grok 规则入口指针（规约正文不在本文件）

> 本文件是 **Grok build / Grok CLI** 在本仓库的规则入口。
> Grok 会自动加载仓库根 `AGENTS.md` 与 `<repo>/.grok/rules/*.md`，因此本文件必须保留，但**只指路**。
>
> **规约正文全部位于 `.agents/`，本文件不抄写条款、不另立一套 Grok 规则。**
> 发生任何冲突，一律以 `.agents/` 为准。产品名：**{{PROJECT_NAME}}**。

## 必读清单（按场景加载，禁止盲目全读浪费 Token）

1. `.agents/README.md`
2. `.agents/workflow.md`
3. `.agents/constraints.md`
4. `.agents/rules.md`
5. `.agents/architecture.md`
6. `.agents/verification.md`
7. `.agents/design.md`
8. `.agents/collaboration.md`（分阶段/多角色仅按其 §2 读本角色最小集）

细则展开见 `docs/rules/00–15`（按需单篇打开）。技能包权威目录：`.agents/skills/`（由 `.grok/config.toml` 的 `[skills].paths` 扫描）。MCP（按需）：Grok 见 `.grok/config.toml`，Claude/Cursor 等见 `.mcp.json`。

## 验证入口

```bash
bash scripts/verify-agent.sh
```

## 维护规则

规约变更只改 `.agents/`；本文件为纯路标，禁止在其中新增、改写或扩写规则条款。禁止把 `.agents/rules.md` 再复制进 `.grok/rules/`。
