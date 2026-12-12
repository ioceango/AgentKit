<!-- agent-kit-core: {{KIT_VERSION}} -->
# .agents/collaboration.md — 多模型协作规约（执行口）

> 本文件规定**多个模型 / 多个 agent 在同一仓库协作**时的角色分工、上下文预算、交接协议与并发互斥。
> 细则展开见 `docs/rules/11-multi-model-collaboration.md`，交接文档用 `docs/templates/handoff-template.md`。
> 适用 Antigravity、多会话 Claude Code / Codex / Grok 并行等一切「同一仓库、多个模型实例」场景。

## 1. 三条根规则

1. **交接靠文档，不靠对话**：跨模型传递的任何信息必须落在编号目录的文档里；对话中只传「文件路径 + 章节号」指针。禁止粘贴长上下文给下一个模型。
2. **按角色加载最小上下文**：每个模型实例只读自己角色的必读集（§2），禁止一次读全套 `.agents/` 与全部细则。
3. **一个编号一个持有者**：同一 FEAT/BUG 编号目录同一时刻只允许一个模型实例写入；要换人必须走交接（§3）。

## 2. 角色与最小上下文

一次迭代按环节拆成四个角色。同一模型可以先后扮演多个角色，但 **Reviewer 必须是不同于 Implementer 的另一个模型实例**（交叉审查）。

| 角色 | 职责 | 必读最小集（按序） | 产出 |
|------|------|--------------------|------|
| Planner | spec / plan / checklist | `.agents/README.md`、`workflow.md`、`constraints.md`、`architecture.md`、`docs/rules/05-iteration.md`、当前编号目录既有文档 | spec.md、plan.md、checklist.md |
| Implementer | 写业务代码 | `.agents/workflow.md`、`rules.md`、`architecture.md`、当前 spec/plan/checklist、命中的个别细则（按需） | 代码 + checklist 勾选 + handoff |
| Reviewer | 交叉审查 | `.agents/rules.md`、`docs/rules/01/03/04`、代码 diff、checklist、test-report | 审查意见写入 handoff 或独立 review 文档 |
| Verifier | 跑验证与端到端 | `.agents/verification.md`、`docs/rules/06-automated-testing.md`、checklist、test-report 模板 | test-report.md + 编号截图 |

**必须（always）**
- 开工前先声明本实例的角色与编号（例如「Implementer @ FEAT-012」），再按上表读文件。
- 发现自己的必读集不够用时，**只补读缺失的那一份**，不整组重读。

**禁止（never）**
- 为小改动把 `docs/rules/01–11` 全部读入或贴进对话。
- Planner 之外的模型重读 spec 全文之外的历史迭代目录。
- 两个实例同时宣称持有同一编号。

## 3. 交接协议（handoff）

角色切换、会话结束、上下文即将溢出时，**必须**在编号目录写 `handoff-<序号>-<角色>.md`（模板 `docs/templates/handoff-template.md`），内容包括：持有者与角色、当前状态、已完成/未完成、关键决策、下一步入口（文件:行）、验证命令与上次结果、已知风险、禁止事项。

**必须**：接手模型先读 handoff 与 spec/plan，再动手；发现 handoff 与代码实际状态矛盾时，停下报告用户，不得自行猜测。
**禁止**：把 handoff 写成对话复述、贴大段代码或日志原文；指针（路径+行号）足够。

## 4. 并发互斥

- 不同编号目录可并行（各自模型实例、各自编号分支）；同一编号目录内禁止并行写入。
- 并行迭代各自在 `feat|fix/<编号>-<slug>` 分支上工作，合入顺序由用户确认，后合入者负责解决冲突并重跑验证。
- 涉及同一文件的跨编号改动，先在 plan.md 声明并请用户排期，不得抢改。

## 5. Antigravity 等 agent 平台产物落地（防双源）

agent 平台自带的产物（Antigravity Artifacts、任务清单、walkthrough 等）**不是第二事实源**，必须落地到编号目录文档：

| 平台产物 | 落地位置 |
|----------|----------|
| Implementation Plan / 方案类 artifact | `plan.md`（平台内只留指针） |
| Task List / 任务清单 | `checklist.md` |
| Walkthrough / 演示记录 / 截图 | `test-report.md` + `test-report/` |
| 模型经验教训（learnings / knowledge） | 沉淀进对应 `docs/rules/0X` 或作为 `.agents/` 变更提案交用户确认；**不得**只留在平台内 |

**必须**：平台内产物与仓库文档不一致时，以仓库文档为准并修正平台侧。
**禁止**：在平台 artifact 里维护一份「平行的 spec/plan」，或把密钥、业务正文写进平台知识库。

## 6. 冲突仲裁

1. 规约冲突：一律以 `.agents/` 为准（细则与 `.agents/` 冲突时改细则）。
2. 模型间意见冲突（如 Reviewer 与 Implementer 对方案有分歧）：各自把理由写进文档，**由用户裁决**；禁止在对话里无限互辩或相互覆盖对方提交。
3. 一切用户确认门（spec / plan / 合并）不因多模型并行而增加或减少；确认门只认用户本人。

## 7. 门禁

`scripts/verify-agent.sh` 检查本文件存在且非空。交接文档（handoff）与 review 文档是编号目录的**可选**文档，不参与四文档强制校验，但一经创建即纳入占位标记检查。
