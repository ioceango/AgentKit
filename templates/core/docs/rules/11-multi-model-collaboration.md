<!-- agent-kit-core: {{KIT_VERSION}} -->
# 11 多模型协作（务实文档接力与五工具速查）

目标：多个模型 / 多会话协作时，**省 Token**（按角色读最小集、轻量档吃大头）、**高质量**（异模型只读审查、产物可追溯）、**零脆弱依赖**（不靠跨厂商重型配置生成器）。执行口径见 `.agents/collaboration.md`。

## 1. 为什么采用「文档接力为主、Subagent 速查为辅」

- 绝大多数工具（Claude Code / Codex / Antigravity / Trae）无法原生调用别家厂商模型，且各人账号里的 Provider/Model ID 高度碎片化；强行在仓库里写死跨 5 厂商模型映射文件极易报错。
- AgentKit 本身含三道人工确认门（⑤ spec、⑦ plan、⑭ 测试），**用编号目录文档当共享内存 + 分阶段切模型开干净会话**，零配置即可实现真·跨厂商协作（例如：高推理模型规划 → 轻量模型编码 → 异厂商模型审查），综合 Token 成本可降 45%–65%。

## 2. Token 预算与浪费对策

| 浪费 / 风险 | 规约对策 |
|-------------|----------|
| 每次重读全套规约 | 入口指针按 `.agents/collaboration.md` §2 仅读角色最小集 |
| 靠粘贴对话交接 | 编号目录 `handoff-<2位序号>-<角色>.md`（≤ 80 行，只给 `路径:行号` 与退出码） |
| 小事过度编排 | S 级微改动（≤ 2 文件、无架构变动）单模型轻量档直做 |
| 轻量模型报错空转 | 同错连败 ≥ 2 次或遇架构缺口立即停手写 `handoff` 升级回 Planner |
| 平台双源漂移 | Antigravity Artifacts 等只留指针，正文落盘编号目录 |

## 3. 交接文档（handoff）与并发规则

- 一份 `handoff` 只服务一次交接；「下一步入口」必须给 `路径:行号` 或函数名；「已完成」必须附真实命令与退出码。禁止粘贴完整文件、长日志或复述整段对话。
- 并行两迭代 = 两条编号分支 + 两个目录（推荐 `git worktree` 物理隔离）；同一编号同一时刻仅允许 1 个持有者。后合入 `develop` 者负责解冲突并重跑全部验证。

## 4. 进阶：五大工具单工具内 Subagent 速查样例（按本机账号按需自配）

> 以下均为**可选本地增强参考**，不强绑安装器与门禁；模型名请替换为你本机已开通的真实 ID 或工具别名，提示词正文中只写「遵循 `.agents/collaboration.md` §2」，禁止复制规约正文。

- **OpenCode (V2)**（原生支持多 Provider 异厂商混搭；文件 `.opencode/agents/<role>.md`，禁用 V1 的 `permission`/`tools`/`maxSteps`）：
  ```yaml
  ---
  description: 只读交叉审查（AgentKit Reviewer）
  mode: subagent
  model: anthropic/claude-sonnet-5-5#high   # 替换为本机实际 provider/model
  steps: 12
  permissions:
    - { action: edit, resource: "*", effect: deny }
    - { action: edit, resource: "docs/**/review-report/**", effect: allow }
  ---
  按 .agents/collaboration.md §2 与 .agents/skills/code-review/SKILL.md 只审不改。
  ```
- **Google Antigravity**（原生扫描 `.agents/agents/<role>.md` 与 `.agents/skills/`；用内置抽象档位 `pro`/`flash`/`inherit`；Artifacts 仅留指针）：
  ```yaml
  ---
  name: kit-reviewer
  description: 只读交叉代码审查
  model: pro
  subagent: true
  mainAgent: false
  commandExecutionPolicy: sandbox
  ---
  按 .agents/collaboration.md §2 只读审查，结论落盘对应编号目录 review-report/。
  ```
- **OpenAI Codex**（`.codex/agents/<role>.toml` 支持按角色设 `model_reasoning_effort` 与物理只读沙箱；可在 `.codex/config.toml` 配 `[agents] max_depth = 1`）：
  ```toml
  name = "kit_reviewer"
  description = "只读审查当前 diff 与 checklist"
  model_reasoning_effort = "high"
  sandbox_mode = "read-only"
  developer_instructions = "按 .agents/collaboration.md §2 只读审查并按阻塞/严重/建议汇报。"
  ```
- **Claude Code**（`.claude/agents/<role>.md` 支持 `opus`/`sonnet`/`haiku`/`inherit` 与 `disallowedTools`、`maxTurns`；单条 `description` 控在 30 字内避免启动告警）：
  ```yaml
  ---
  name: kit-reviewer
  description: 只读代码审查并输出阻塞/严重缺陷清单
  model: opus
  tools: Read, Glob, Grep, Bash
  disallowedTools: Edit, Write
  maxTurns: 12
  ---
  按 .agents/collaboration.md §2 与 code-review skill 只审不改，输出 path:line 依据。
  ```
- **Trae**（原生读 `AGENTS.md`、`.trae/rules/` 与 `.agents/skills/`）：不臆造 `.trae/agents/`；直接用 `.agents/collaboration.md` §3 的 4 句阶段短口令在 Trae 中分会话切模型，或在 UI Custom Agent 面板建 4 个角色并配好 `Tool Call Rounds`。

## 5. 不合格信号

- 把 `docs/rules/01–15` 或聊天记录全量粘贴给下一个模型。
- Reviewer 顺手改业务代码；Antigravity Artifact 与 `plan.md` 内容分叉；`handoff` 含「待补充」占位。
