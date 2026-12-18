# .agents/design.md — 视觉与交互设计

> 非安全红线。本项目为纯 CLI + Markdown 治理骨架，无 Web/GUI 前端界面。
> 产品名：**AgentKit**。由项目维护；套件升级不会覆盖已有内容。

## 1. 原则

- 本项目**无 Web UI**，端到端截图门禁（`.agents/verification.md` §3.1）默认适用零 UI 豁免（具体迭代仍在 `checklist.md` 中显式注明）。
- 所有面向人类与 AI 的文档、模板与 CLI 输出保持**克制、精简、高信息密度**，禁止堆砌装饰性排版或冗长套话。

## 2. 文档与模板风格约定

| 维度 | 约定 |
|------|------|
| 语言 | 中文为主，专业术语/命令/路径保留英文原词 |
| 指针文件 | 纯路标，控制在 1 屏内，禁止抄写规约正文 |
| 执行口（`.agents/*.md`） | 用表格 + `必须/禁止` 列表直给口径，避免散文 |
| 细则（`docs/rules/`） | 展开解释原因、反例与不合格信号，与 `.agents/` 不双源冲突 |
| 模板版本号标记 | core 文件顶部保留 `<!-- agent-kit-core: {{KIT_VERSION}} -->`（脚本用 `# agent-kit-core: {{KIT_VERSION}}`） |

## 3. CLI 输出约定

- `install-agent-kit.sh` 输出采用对齐前缀：`core write/skip`、`overlay write/skip`、`adapter write/skip`、`optional write/skip`，结束明确打印 `install ok`。
- `verify-agent.sh` 一次性汇总全部问题项再 `exit 1`，便于调用方一轮修完；通过时输出 `✓ 文档合规 gate 通过`。
- 所有错误提示清晰指向具体文件路径与修复动作，禁止吞错或输出模糊提示。
