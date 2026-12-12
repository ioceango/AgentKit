# Grok 规则入口指针（规约正文不在本文件）

> 本文件是 **Grok build / Grok CLI** 在本仓库的规则入口。
> Grok 会自动加载仓库根 `AGENTS.md` 与 `<repo>/.grok/rules/*.md`，因此本文件必须保留，但**只指路**。
>
> **规约正文全部位于 `.agents/`，本文件不抄写条款、不另立一套 Grok 规则。**
> 同时请读取仓库根 `AGENTS.md`（同为指针）。发生任何冲突，一律以 `.agents/` 为准。
>
> 产品名：**{{PROJECT_NAME}}**。

## 必读清单（开工前按序读完，不可跳过）

1. `.agents/README.md`
2. `.agents/workflow.md`
3. `.agents/constraints.md`
4. `.agents/rules.md`
5. `.agents/architecture.md`
6. `.agents/verification.md`
7. `.agents/design.md`
8. `.agents/collaboration.md`（多 agent 场景必读）

细则展开见 `docs/rules/`。技能包权威目录：`.agents/skills/`（由 `.grok/config.toml` 的 `[skills].paths` 扫描）。MCP：通用清单 `.mcp.json`，Grok 专有超时/环境变量写在 `.grok/config.toml`。

## 验证入口

```bash
bash scripts/verify-agent.sh
```

## 维护规则

规约变更只改 `.agents/`；本文件为纯路标，禁止在其中新增、改写或扩写规则条款。禁止把 `.agents/rules.md` 再复制进 `.grok/rules/`。
