# .agents/architecture.md — 系统架构与模块职责

> 本文件规定「改哪里」。由项目维护；套件升级不会覆盖已有内容。
> 产品名：**AgentKit**。与 `constraints.md` 冲突时先改本文或约束，使二者一致。`workflow.md` 的确认门不因架构差异而取消。

## 1. 系统一块图

AgentKit 是无服务端、无数据库的纯静态模板与 CLI 安装/门禁套件：

```
AgentKit 仓库
├── install-agent-kit.sh          # 安装/一键升级入口：参数校验 + 迁移/接管 + 按分层落盘 + 调门禁
├── lib/kit_helper.py             # 零依赖辅助 CLI 入口：name/slug 推断、§1.1 保护区回填与模板替换
├── lib/stack_detector.py         # 零依赖只读探测引擎：跨子包栈/DB/中间件/鉴权与 AI SDK 探测及草案渲染
├── VERSION / CHANGELOG.md        # 套件版本单一事实源与变更记录
├── README.md / LLM-PROMPT.md     # 人类入口（含一句话 Prompt & 最新图表）& Agent 四分支自驱手册
├── templates/                    # 分发给目标项目的模板树（按 4 层隔离）
│   ├── core/                     #   通用执行口(.agents)、全栈与纵深安全细则(00–15)、五模板、verify/render 脚本
│   ├── overlay/                  #   项目私有占位 + profiles/ 五类场景预设
│   ├── adapters/                 #   各 AI 工具纯路标指针（AGENTS/CLAUDE/grok/trae）
│   └── optional/                 #   可选能力（CI workflow、MCP、Grok 配置、code-review skill）
│
└── [本仓自用治理层]               # AgentKit 自身接入骨架后的治理文件
    ├── .agents/                  #   本仓单一事实源（core + 本仓 overlay）
    ├── AGENTS.md / CLAUDE.md     #   本仓工具入口纯路标
    ├── .grok/ / .trae/           #   Grok / Trae 纯路标与 skills 扫描配置
    ├── scripts/                  #   本仓门禁 verify-agent.sh 与图表渲染 render-diagram.sh
    ├── .github/workflows/        #   CI 文档门禁工作流
    └── docs/                     #   本仓文档（assets/ 稳定图表 + features/ + bug-fix/ + rules/ + templates/）
```

## 2. 模块职责（改哪里）

| 模块或目录 | 只做 | 禁止 |
|------------|------|------|
| `install-agent-kit.sh` & `lib/{kit_helper,stack_detector}.py` | 参数校验、缺省推断、迁移/接管、存量栈与安全/AI 探测、分层渲染与 §1.1 保活 | 覆盖目标仓已有 overlay 或第三方 `.agents/` 非受控目录；写入业务硬编码 |
| `templates/core/` | 跨项目全栈 `.agents` 执行口、`docs/rules/00–15`、`docs/templates/`、`scripts/{verify-agent,render-diagram}.sh` | 写死来源产品业务规则、私有模型名或密钥 |
| `templates/overlay/` | 目标项目首次初始化用默认占位与 `profiles/` 五类场景预设 | 填入 AgentKit 自身或特定业务产品的私有架构细节 |
| `templates/adapters/` | 各工具最短纯路标指针（只指路 `.agents/`） | 复制红线条款、扩写规则正文 |
| `templates/optional/` | 按 CLI 开关启用的可选能力（CI / MCP / skills / 角色适配器） | 默认强行污染未开启该开关的目标仓 |
| 本仓 `.agents/` & `docs/` | 治理 AgentKit 自身开发迭代；`docs/features/FEAT-NNN-<slug>/` 与 `docs/bug-fix/BUG-NNN-<slug>/` 存放本仓每次迭代的四份文档与图表 | 与 `templates/` 职责混淆（本仓私有内容不回流 `templates/overlay/`） |

## 3. 数据与文档约定

- 无数据库、无持久化运行时状态。
- 本仓迭代文档约定：
  - 统一使用编号目录 `docs/features/FEAT-NNN-<slug>/` 与 `docs/bug-fix/BUG-NNN-<slug>/`（含 `spec.md`、`plan.md`、`checklist.md`、`test-report.md`），由 `scripts/verify-agent.sh` 自动校验并登记在对应索引表；每个编号目录在文档头注明关联 Git 分支名。

## 4. 扩展点

- **新增通用细则**：落在 `templates/core/docs/rules/<NN>-<slug>.md`，同步 `.agents/rules.md` 索引与 `templates/core/scripts/verify-agent.sh` 的 `REQUIRED_RULES`。
- **新增 AI 工具入口指针**：落在 `templates/adapters/`，在 `install-agent-kit.sh` 的 `install_adapters` 注册，并加入 `verify-agent.sh` 指针校验。
- **新增可选能力（技能 / 角色适配器 / CI / MCP）**：落在 `templates/optional/`，在 `install-agent-kit.sh` 通过 `--with-*` 开关按需启用，保证存量项目向后兼容。
