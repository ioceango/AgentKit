<!-- agent-kit-core: {{KIT_VERSION}} -->
# .agents/collaboration.md — 务实多模型协作规约（执行口）

> 本文件规定**分阶段切换模型 / 多会话 / 多工具协作**时的角色分工、复杂度分档、最小上下文、交接协议与并发互斥。
> 细则与五工具进阶 Subagent 速查样例见 `docs/rules/11-multi-model-collaboration.md`，交接模板见 `docs/templates/handoff-template.md`。
> 适用 OpenCode、Antigravity、Codex、Claude Code、Trae 等任意工具组合，**零插件、零硬编码模型 ID、开箱即用**。

## 1. 三条根规则

1. **交接靠仓库文档，不靠粘贴对话**：跨模型/跨会话传递的所有上下文落在编号目录文档里；对话中只给「文件路径 + 章节/行号」指针。
2. **按角色加载最小上下文**：每个新会话/子 Agent 只读自己角色的必读最小集（§2），禁止为小步骤全读 `.agents/` 八份与全套细则。
3. **一个编号一个持有者**：同一 FEAT/BUG 编号目录同一时刻只允许一个模型实例写入；换人必须先落 `handoff`（§4）。

## 2. 复杂度分档、四角色模型档位与最小上下文

### 2.1 复杂度分档（避免微任务过度编排）

| 档位 | 判定特征 | 推荐协作方式 |
|------|----------|--------------|
| **S（微改动）** | ≤ 2 文件、无架构/接口/库变动、**非安全高敏域**的明确小修 | **单模型（轻量档）直做** + `spec/plan/checklist` **合并 1 次编码前确认** + 豁免 PNG 图表 + 跑门禁，不拆四角色 |
| **M（常规迭代）** | 3–10 文件或跨前后端，或虽 ≤2 文件但触及鉴权/权限/资金/上传/外部 URL/密钥/LLM Tool 安全域 | 高推理 Planner → 轻量 Implementer → 严谨/异模型 Reviewer → Verifier |
| **L（复杂/高风险）** | 改库/鉴权/中间件/并发/跨模块重构/并行多迭代 | 完整四角色 + `git worktree` 隔离 + 强制异厂商交叉审查 + 全套 PNG 图表 |

### 2.2 四角色模型档位、最小上下文与权限边界

同一工具内切模型开新会话，或跨工具切换均可；**Reviewer 优先使用与 Implementer 不同的模型实例（或独立干净只读会话）**。

| 角色 | 模型档位画像 | 必读最小集（按序，禁多读） | 写权限边界 | 标准产出 |
|------|-------------|---------------------------|-----------|----------|
| **Planner** | 高推理（Opus / Gemini Pro / GPT High） | `README`、`workflow`、`constraints`、`architecture`、`docs/rules/05`（涉安全高敏域加读 `15`）、当前编号既有文档 | **仅写编号目录文档**，禁改业务代码 | `spec.md`、`plan.md`、`checklist.md`、`diagrams/*.png` |
| **Implementer** | 轻量高性价比（Flash / Sonnet / Codex Low） | `workflow`、`rules`、`architecture`、当前 `spec/plan/checklist`、命中域的 1–2 份细则（如 `07/12/13/14/15`） | 改业务代码 + 单测 + 勾 checklist（**禁改 `spec.md` 结论**） | 代码变更 + `checklist.md` + `handoff-*.md` |
| **Reviewer** | 严谨 / 优先异模型 | `rules`、`docs/rules/01/03/04`（及命中域细则如 `14/15`）、`git diff`、`checklist`、`test-report` | **严格只读业务代码**，仅写审查报告 | `review-report/R<NN>-<YYYY-MM-DD>.md`（记录模型名） |
| **Verifier** | 低成本命令驱动（轻量档） | `verification`、`docs/rules/06`、`checklist`、`test-report` 模板 | 跑门禁/测试/截图 + 写 `test-report`（禁改业务源码） | `test-report.md` + `test-report/S01-*.png` |

**动态升级熔断**：Implementer 对同一问题连续修复 **2 次仍失败**，或发现 `plan.md` 存在架构缺口，必须停手写 `handoff` 升级回高推理 Planner 重新诊断，禁止死循环烧 Token。

## 3. 四句跨工具通用阶段启动短口令（复制即用）

- **Planner**：`角色：Planner @ <FEAT/BUG-NNN>。仅按 .agents/collaboration.md §2 加载最小集，评估复杂度（S/M/L）：若为 S 级一次性合并产出精简 spec+plan+checklist 停下等我 1 次确认；若为 M/L 级先产 spec.md（附 ./diagrams/*.png）停在确认门 ⑤，确认后再写 plan.md 与 checklist.md；禁止改业务代码。`
- **Implementer**：`角色：Implementer @ <FEAT/BUG-NNN>。仅按 .agents/collaboration.md §2 读当前 spec/plan/checklist 与命中细则，在编号分支编码、补单测、勾 checklist 并写 ≤80 行 handoff；禁改 spec 结论，同错连败 2 次即停手升级。`
- **Reviewer**：`角色：Reviewer @ <FEAT/BUG-NNN>。只审不改，按 .agents/skills/code-review/SKILL.md 仅基于 git diff、checklist 与命中细则审查，落盘 review-report/R<NN>-<日期>.md 并记录本会话模型名。`
- **Verifier**：`角色：Verifier @ <FEAT/BUG-NNN>。仅读 .agents/verification.md §1.1 与 checklist，依次执行 verify-agent.sh 与分层测试命令，按真实退出码写 test-report.md（含编号截图或豁免），停在确认门 ⑭。`

## 4. 交接协议（handoff）与并发互斥

- 角色切换、会话结束、连败升级或上下文将满时，写 `handoff-<2位序号>-<角色>.md`（模板 `docs/templates/handoff-template.md`，**严格控制在 80 行以内**），只写状态、已完成（命令+退出码）、下一步入口（`路径:行号`）、关键决策与禁改事项；禁止粘贴长日志或完整文件。
- 接手模型先读最新 `handoff` 与 `spec/plan`；若 `handoff` 与代码实际矛盾，停下报告用户，不得猜测。
- 并行多迭代各自用独立编号分支（推荐 `git worktree`），合入顺序由用户排定，后合入者解决冲突并重跑验证。

## 5. Antigravity 等平台产物落地（防双源）

| 平台产物 | 落地位置 |
|----------|----------|
| Implementation Plan / 方案 artifact | `plan.md`（平台内只留指针） |
| Task List / 任务清单 | `checklist.md` |
| Walkthrough / 演示截图 | `test-report.md` + `test-report/` |
| 经验教训（learnings / knowledge） | 沉淀进 `docs/rules/0X` 或作为 `.agents/` 提案经用户确认落盘，**不得**只留平台内 |

平台产物与仓库文档不一致时，以仓库文档为准。

## 6. 冲突仲裁与门禁

- 规约冲突以 `.agents/` 为准；模型间意见分歧各自落盘文档**交用户裁决**，禁止互辩或互相覆盖提交。
- 用户确认门（⑤/⑦/⑭，S 级合并为编码前 1 次 + ⑭）只认用户本人。`scripts/verify-agent.sh` 检查本文件非空，并对新建的 `handoff-*.md`（非空、无占位、≤ 80 行）、`review*.md`、`review-report/*.md`（非空、无占位）执行门禁校验。
