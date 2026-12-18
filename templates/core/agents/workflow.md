<!-- agent-kit-core: {{KIT_VERSION}} -->
# .agents/workflow.md — 迭代流程与用户确认门

> 本文件规定「什么时候才允许改业务代码」。这是最高优先级的流程约束。
> 展开见 `docs/rules/05-iteration.md` 与 `docs/rules/08-git.md`。

## 1. 强制流程（禁止跳步）

任何**需求**或**Bug 修复**，在写业务代码之前必须依次完成：

```
① 判定类型（需求 / Bug）与复杂度分档（S / M / L）
② 取下一个全局编号
③ 建编号目录
④ 写 spec.md（M/L 级附 ./diagrams/*.png 业务流程图）
⑤ 【用户确认 spec】 ← 硬性门
⑥ 写 plan.md（M/L 级附 ./diagrams/*.png 架构/时序/流程图 + 禁改清单）
⑦ 【用户确认 plan】 ← 硬性门
⑧ 生成 checklist.md
⑨ 才允许改业务代码
⑩ 按 .agents/verification.md 执行验证（⓿ 门禁 → 分层测试）
⑪ 有 UI 则编号截图写入 `test-report/S01-*.png` 并在 `test-report.md` 引用归档
⑫ 登记索引；改表同步表结构目录；架构/时序/用法变化同步项目级 `README.md` 与稳定图表
⑬ 若仓库已有 `.git`：确保 `develop` 存在（没有则从 `main` 创建），在本迭代编号分支提交推送
⑭ 【用户确认测试通过】 ← 硬性门
⑮ 编号分支 `--no-ff` 合入 `develop` 并删除工作分支，提醒用户本人从 `develop` 向 `main` 提 PR（agent 永不改 `main`）
```

**多模型协作**：分阶段切换模型或多会话协作时，上述环节按角色拆分（Planner → ①–⑧，Implementer → ⑨，Reviewer 交叉审查，Verifier → ⑩–⑫），每个角色仅加载最小上下文，交接走 `handoff` 文档，一个编号一个持有者。执行口径见 `.agents/collaboration.md`。

**S 级微改动合并确认快通道**（≤ 2 文件、无架构/接口/库变动，**且不触及认证会话、权限/多租户、资金/额度扣减、外部 URL/文件解析、密钥密码学、LLM Tool/RAG 等安全高敏域**）：仍须先建编号目录与四文档，但允许单模型一次性合并呈交精简版 `spec.md + plan.md + checklist.md`（豁免 PNG 图表与多角色拆分），将编码前确认门 **⑤ 与 ⑦ 合并为 1 次用户确认**，获批后进入 ⑨ 编码，完成后在 ⑭ 停下做测试通过确认（全流程共 2 次停顿）。**M/L 级迭代及一切安全高敏改动**仍须分步走 ⑤ → ⑦ → ⑭ 三道独立确认门并加载 `docs/rules/15-system-security.md`。

**必须（always）**
- M/L 级在 ⑤、⑦ 与 ⑭ 三处分别停下来等用户确认（S 级按快通道在「⑤+⑦ 合并门」与 ⑭ 两处停下），不得自行推进。
- 编号目录必须在写任何业务代码之前建立（存量代码库首次接入适用「存量豁免 + 增量纳管」，不为历史提交补建旧 FEAT）。
- 涉及表结构变更时，`plan.md` 写明表变更与回滚，并更新表结构目录（若有）。

**禁止（never）**
- 未确认 `spec.md` / `plan.md` 就修改业务代码。
- 边写代码边补 spec，或事后倒推 spec。
- 跳过 `checklist.md` 直接进入编码。

## 2. 编号目录规范

| 类型 | 目录 | 命名格式 |
|------|------|---------|
| 需求 | `docs/features/` | `FEAT-<3位序号>-<英文短slug>/` |
| Bug | `docs/bug-fix/` | `BUG-<3位序号>-<英文短slug>/` |

规则：
1. 序号为 3 位数字，**全局单调递增、不复用、不回填**；需求与 Bug 各自独立计号。
2. slug 为英文小写 + 短横线，例如 `FEAT-005-batch-export`、`BUG-003-empty-list`。
3. 每个编号目录下**固定四份文档，缺一不可**：`spec.md`、`plan.md`、`checklist.md`、`test-report.md`。
4. 四份文档均不得留空、不得保留未完成标记。
5. 结构沿用 `docs/templates/{spec,plan,checklist,test-report}-template.md`。
6. 新增迭代必须登记到 `docs/features/README.md` 或 `docs/bug-fix/README.md` 索引表。
7. 目录一旦建立即为长期追溯资产，不得重命名或删除；作废迭代把状态改为「已废弃」并在 `spec.md` 写明原因。

## 3. 取号方法（先查再建）

```bash
ls docs/features   # 取现有最大 FEAT 号 + 1
ls docs/bug-fix    # 取现有最大 BUG 号 + 1
```

索引表底部的「下一个可用编号」为参考值，**建目录前仍须用上述命令复核**。

## 4. 各文档职责与可视化图表

| 文档 | 必须写清 |
|------|---------|
| `spec.md` | 背景与问题、复杂度分档（S/M/L）、目标与非目标、业务流程（M/L 级附 `./diagrams/*.png`）、功能需求、验收标准（AC 逐条可判定）、异常边界与影响面 |
| `plan.md` | 技术方案与取舍、架构/时序/流程图（M/L 级附 `./diagrams/*.png`）、涉及文件清单（新增/修改/**禁改**）、分步实施顺序、数据/中间件/API 变更、风险与回滚 |
| `checklist.md` | 与 AC/异常一一对应的完成项，覆盖全栈专项、交叉审查、验证项与文档同步；不适用项写明豁免理由 |
| `test-report.md` | 真实执行过的分层命令、退出码、输出摘要、AC 逐条对照、回归用例定位、编号截图引用（或零 UI 豁免）、遗留风险、最终结论 |

**可视化 PNG 图表（`./diagrams/`，与 `./test-report/` 验收截图严格分离）**
- M/L 级迭代禁止仅以粗糙 ASCII 线框图替代关键架构、时序与业务流程图，应使用 `scripts/render-diagram.sh`（或本机绘图工具）导出高清 PNG 存至该迭代 `./diagrams/`，经视觉检查无裁切/重叠后嵌入 Markdown。
- S 级微改动（≤ 2 文件、无流程/架构变化）在文档写明「S 级微改动豁免图表」即可。
- `scripts/verify-agent.sh` 自动校验 `spec.md` / `plan.md` 中引用的 `./diagrams/*.png` 真实存在且非空。

**测试报告红线**：只允许写**实际执行过**的验证结果。未执行的步骤必须显式标注为未执行，禁止编造命令输出、用例数量或结论。

**端到端 / 截图（有 UI 的迭代强制，细则见 `.agents/verification.md`）**
- 有 UI 的迭代必须跑端到端，禁止只靠 curl 或读代码宣称 UI 完成。
- 截图只放该迭代 `test-report/S<2位>-<slug>.png` 并在 `test-report.md` 表格引用。

## 5. Bug 修复附加要求

- `spec.md` 必须包含：复现步骤、根因分析（定位到具体文件与代码行为）、影响范围。
- 必须补一条回归用例，注释注明迭代编号（例如 `# BUG-002 回归`）。
- 禁止只改表象而不处理根因；若确实只能缓解，需在 `spec.md` 与 `test-report.md` 显式说明。

## 6. 归档与完成

- 迭代完成后把索引表状态改为「已完成」，并更新「下一个可用编号」。
- 架构变更同步 `.agents/architecture.md`；**架构图、时序图或对外使用方式变更时，同步项目级 `README.md` 及稳定路径图表（如 `docs/assets/*.png`）**，保持历史 `FEAT-NNN/diagrams/` 快照不可变。
- 完成定义见 `.agents/verification.md`。

## 7. Git 提交与分支（有 `.git` 时强制）

分支模型：`main` ← `develop` ← `feat|fix/<编号>-<slug>`。展开见 `docs/rules/08-git.md`。

**必须（always）**
- 开工前检查 `develop` 是否存在，没有就从 `main` 创建：`git checkout -b develop main`。
- 工作分支名含同一编号：`feat/FEAT-<3位>-<slug>` 或 `fix/BUG-<3位>-<slug>`，从 `develop` 切出。一条分支只做这一个编号（多迭代并行推荐 `git worktree`）。
- 提交与推送**默认只落在本迭代编号分支**，而不是 `main` 或 `develop`。
- 提交主题含已存在的 `FEAT-<3位>` 或 `BUG-<3位>`，格式：`<type>(FEAT-012): …`（仅首次接入或升级治理骨架本身豁免为 `chore(agent-kit): 初始化/升级治理骨架`）。
- 用户确认测试通过后，把编号分支 `--no-ff` 合入 `develop` 并删除工作分支，随后提醒用户本人从 `develop` 向 `main` 提 PR。

**禁止（never）**
- 把迭代提交直接做在 `main` 或 `develop` 上；以任何方式把代码合入 `main`。
- 用户未确认测试通过就把编号分支合入 `develop`。
- 无编号、编号目录尚不存在（骨架 `chore(agent-kit)` 提交除外）、或把多个 FEAT/BUG 打进同一次提交。
- 对 `main`、`develop` force-push；改写已推送历史；提交 `.env`、密钥或敏感正文。

无 `.git` 时不把「未 git commit」当作不合格。
