# AgentKit 一句话集成 / 升级提示词与 Agent 执行手册（LLM-PROMPT）

> 本文件既是**给人复制的一句话入口**，也是**给 AI 编码助手（OpenCode / Antigravity / Codex / Claude Code / Trae 等）直接读取执行的确定性 Runbook**。

---

## 一、直接复制发给 AI 助手（一句话 Prompt）

在目标项目根目录打开任意 AI 编码助手，发送下面**任意一句**即可：

- **本机已克隆 AgentKit**：
  > 按 `<AgentKit本地路径>/LLM-PROMPT.md` 为当前项目自动集成或升级 AgentKit 骨架（自动识别新项目/存量代码库/旧骨架，涉及迁移或接管先向我确认，完成后跑通门禁）。
- **本机未克隆（给 Git 地址）**：
  > 从 `<AgentKit Git URL>` 临时获取并按其中 `LLM-PROMPT.md` 为当前项目自动集成或升级 AgentKit 骨架（自动识别新项目/存量代码库/旧骨架，涉及迁移或接管先向我确认，完成后跑通门禁并清理临时目录）。

（可在括号里顺带补充期望场景，如「纯后端 API 项目」「开启 CI 和 code-review skill」，减少追问。）

---

## 二、Agent 执行 Runbook（编码助手严格按序执行）

你正在为目标仓库集成或升级 **AgentKit 全栈治理骨架**（确认门、编号迭代、多工具纯路标、全栈与纵深安全通用细则 `00–15`、PNG 图表渲染脚本与门禁）。**严禁**把来源业务代码、密钥或私有红线拷入目标仓，**严禁**静默覆盖已有业务 overlay 或第三方 `.agents/` 自定义目录。

### Step 0：定位套件与推断参数（免手工索要已可推断的信息）

1. **获取 `KIT`**：
   - 若用户给出本地路径，确认 `$KIT/install-agent-kit.sh` 存在；
   - 若用户仅给出 Git URL，浅克隆至系统临时目录（`git clone --depth 1 <URL> <tmp>`），全流程完成后删除该临时目录。
2. **确认 `ROOT`**：默认为当前工作区根目录（除非用户另行指定）。
3. **自动推断 `NAME` / `SLUG`**：`install-agent-kit.sh` 已支持缺省自动推断（依次从既有 `AGENTS.md` / `00-*-rules.md` / `package.json` / `pyproject.toml` / `go.mod` / `Cargo.toml` / 目录名推导），仅当用户明确指定或推导结果不合理时才传 `--name` / `--slug`。

### Step 1：探测目标仓形态并走对应分支（四选一）

先只读检查目标仓是否已有 `.agent/`、`.agents/`、业务源码，再按以下 4 种情况执行：

#### 场景 A：空仓 / 新起项目
1. 若用户未说明项目形态，简短询问 1 次确定 `--profile`（`web-fullstack` / `backend-api` / `frontend` / `cli-lib` / `monorepo`）以及是否开启 `--with-ci --with-review-skill`。
2. 执行初始化：
   ```bash
   bash "$KIT/install-agent-kit.sh" --root "$ROOT" --profile <preset> --with-ci --with-review-skill
   ```
3. 根据项目实际情况，引导用户补齐 `.agents/{constraints,architecture,design}.md` 与 `.agents/verification.md` §1.1 的真实命令。

#### 场景 B：存量已有业务代码仓（首次接入骨架）
1. 执行只读探测与接入（自动识别语言/框架/DB/中间件/UI/测试脚本，生成 overlay 草案，绝不改任何业务源码；若仓库已有手写 `AGENTS.md` / `CLAUDE.md`，先向用户确认后追加 `--adopt-agents` 先备份原文件再接入）：
   ```bash
   bash "$KIT/install-agent-kit.sh" --root "$ROOT" --detect-stack --with-ci --with-review-skill
   ```
2. 向用户展示终端输出的**「已识别项 / 待确认项」**画像，提醒用户复核 `.agents/{architecture,constraints,design}.md` 与 `verification.md` §1.1 草案。
3. 明确告知并遵守**「存量豁免 + 增量纳管」**：不为接入前的历史提交补建旧 FEAT 目录，后续首个新需求从 `FEAT-001` 起走完整确认门。

#### 场景 C：旧版 AgentKit 仓（`.agent/` 1.0–1.1 或旧版 `.agents/` 1.2–1.3）
1. **先预览（禁止直接盲升）**：
   - 若是 `.agent/` 老仓：先向用户说明需迁至 `.agents/`（旧目录重命名为 `.agent.bak.<ts>` 备份），获确认后先预览再升级：
     ```bash
     bash "$KIT/install-agent-kit.sh" --root "$ROOT" --upgrade --migrate-dot-agent --dry-run
     bash "$KIT/install-agent-kit.sh" --root "$ROOT" --upgrade --migrate-dot-agent
     ```
   - 若已是 AgentKit 管理的 `.agents/`（文件首行含 `agent-kit-core:`）：
     ```bash
     bash "$KIT/install-agent-kit.sh" --root "$ROOT" --upgrade --dry-run
     bash "$KIT/install-agent-kit.sh" --root "$ROOT" --upgrade
     ```
2. 确认日志显示业务 overlay 为 `skip` 且 `.agents/verification.md` 显示 `preserved §1.1`。

#### 场景 D：已有第三方 / 团队自建 `.agents/`（无 `agent-kit-core:` 头标记）
1. 先跑只读预览检出冲突清单：
   ```bash
   bash "$KIT/install-agent-kit.sh" --root "$ROOT" --upgrade --dry-run
   ```
2. **停下来向用户展示冲突文件清单**，并明确告知：
   - 第三方子目录（如 `.agents/rules/`、`.agents/workflows/`、`.agents/skills/<custom>/`、`.agents/agents/`）会**始终只读保留不动**；
   - 无受控标记的同名核心文件会先原样备份到 `.agents/.backup-<ts>/` 再接入。
3. **获得用户明确确认后**执行：
   ```bash
   bash "$KIT/install-agent-kit.sh" --root "$ROOT" --upgrade --adopt-agents
   ```
4. 引导用户对照 `.agents/.backup-<ts>/` 将原有团队私有规则迁入 overlay（`constraints.md` / `architecture.md`）。

> 若目标仓已有 Playwright MCP cli 且用户明确要求挂载，可追加 `--with-mcp --mcp-cli <相对 ROOT 路径>`。

### Step 2：统一门禁验证与收尾汇报

1. 运行门禁并如实汇报退出码：
   ```bash
   bash "$ROOT/scripts/verify-agent.sh"
   ```
2. 向用户输出精简交付摘要：
   - 本次执行的模式（新初始化 / 存量探测 / 一键升级 / 备份接管）与版本号；
   - 新增/更新/保留/备份的文件摘要；
   - 需用户人工复核的 Overlay 项（`constraints.md`、`architecture.md`、`verification.md` §1.1）；项目专属扩展规则可写入 `docs/rules/custom/` 并登记于 `docs/rules/custom/README.md`（切勿直接改 `00–15`）；
   - 若本次触发了迁移或接管产生了 `.agent.bak.*` / `.agents/.backup-*` 备份目录，提醒用户先核对并清理/移出备份目录（或加入 `.gitignore`），**切勿盲目 `git add .` 将备份提交进仓库**；
   - 建议的首次提交命令（符合 `docs/rules/08-git.md` 骨架提交豁免）：
     ```bash
     git status   # 确认无 .agent.bak.* / .agents/.backup-* 等临时备份目录
     git add . && git commit -m "chore(agent-kit): 初始化/升级治理骨架"
     ```
3. **禁止**：把密钥写入 overlay；把 `docs/rules/00–15` 全文复制到 `AGENTS.md`；未经用户确认自动强推或改动 `main` 分支；为装骨架本身在目标仓新建业务 `FEAT` 目录。
