# Changelog

## 1.3.0

- **多模型协作规约**（面向 Antigravity 等多 agent 场景，目标：高效、高质量、省 token）：
  - 新增 `.agents/collaboration.md` 执行口：四角色（Planner / Implementer / Reviewer / Verifier）
    角色化最小上下文、handoff 交接协议、编号独占并发互斥、模型意见冲突交用户裁决、
    Antigravity Artifacts / Task List / Walkthrough / learnings 落地映射（防双源）、
    Reviewer 必须异模型交叉审查。
  - 新增 `docs/rules/11-multi-model-collaboration.md` 细则展开：三大浪费对策表、
    角色矩阵、token 预算参考、交接文档写法与反例、并发场景规则、不合格信号。
  - 新增 `docs/templates/handoff-template.md` 交接文档模板（编号目录内 `handoff-<序号>-<角色>.md`）。
- 门禁与同步：`verify-agent.sh` 必检清单纳入 `collaboration.md` 与细则 `11`，
  编号目录内 `handoff-*.md` / `review*.md` 一经创建即纳入占位标记检查；
  `.agents/README.md`（八份按角色加载 + Antigravity 入口映射）、`workflow.md`、`rules.md` 索引、
  `verification.md` 判定项、四份适配器指针、`00`/`10` 细则交叉引用全部同步为 `00–11`。
- 安装器无需改动：新文件随 core/overlay 树自动安装。
- 顺带修复 `verify-agent.sh` 潜在崩溃：4 处提示文案中变量名后紧跟全角标点
  （如 `$index_rel：`），UTF-8 locale 下 bash 会把全角字符并入变量名，`set -u` 下
  触发 `unbound variable` 直接退出（仅在「指针未指向 .agents/」「目录命名不合规」
  「编号未登记索引」等原本就应报错的路径触发）。统一改为 `${var}` 写法。

## 1.2.0

- **破坏性**：治理目录更名 `.agent/` → `.agents/`，对齐 AI 工具生态的 `.agents/skills/` 标准发现路径；
  覆盖 core/overlay 模板、adapters、installer 映射/断言/文案、门禁模板与细则文本。历史 changelog 条目保留旧名。
- opencode：项目技能（`.agents/skills/`）不再需要 `skills.paths` 桥接，默认发现路径直接生效。
- Git 规约引入三分支模型 `main / develop / feat|fix 编号分支`：开工前检查并自动从 `main` 创建 `develop`；每次迭代默认只提交到本迭代编号分支；用户确认测试通过后才合入 `develop`；`main` 一律由用户本人从 `develop` 提 PR 更新，禁止 agent 以任何方式合入。

## 1.1.0

- core 增加与业务无关的 `docs/rules/00`–`10`（代码、日志、工程原则、分层与模式、迭代、测试、数据库、Git、部署、上下文/tokens）。
- `LLM-PROMPT.md`：空仓或已有骨架时让模型执行安装器。
- 安装器打印 `mode=empty|existing`；门禁校验十条细则非空。
- `.agent/rules.md` 改为执行口 + 索引，避免与细则双源。

## 1.0.0

- 从治理核抽出可安装套件：`.agent/` 七文件、纯路标指针、`verify-agent.sh`。
- overlay 仅为占位，不含来源产品的认证/存储/文件限额红线。
- 可选：`--with-mcp`（必须同时给 `--mcp-cli`）、`--with-ci`、`--with-review-skill`。
