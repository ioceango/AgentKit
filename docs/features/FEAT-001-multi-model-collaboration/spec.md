# Spec：全栈工程规范升级、务实多模型协作、PNG 图表化与新旧项目一键适配

> 迭代号：`FEAT-001-multi-model-collaboration` · 关联分支：`feat/FEAT-001-multi-model-collaboration`  
> 目标版本：`1.3.0`（在当前分支一次收敛落地）  
> 本文档聚焦**「做什么、为什么做、做到什么标准」**；具体架构、脚本机制与文件改动见同目录 [`plan.md`](./plan.md)。

## 基本信息

| 项 | 内容 |
|----|------|
| 迭代号 | `FEAT-001-multi-model-collaboration` |
| 关联分支 | `feat/FEAT-001-multi-model-collaboration` |
| 复杂度分档 | L（套件核心规约、全栈细则、安装升级引擎与门禁联动） |
| 适用域 | 纯 CLI + Markdown 治理骨架（零 Web UI / 无持久库 / 无中间件，本仓自身迭代适用对应豁免；分发模板全面覆盖全栈项目） |
| 优先级 | P1（重要） |
| 创建 / 更新日期 | 2026-12-18 / 2026-12-19 |
| 确认状态 | ✅ 已确认（用户确认，2026-12-19） |

---

## 1. 背景与问题

`feat/FEAT-001-multi-model-collaboration` 初始提交已在规约层加入了 `.agents/collaboration.md`、细则 `11` 与 `handoff` 模板，但结合 OpenCode、Antigravity、Codex、Claude Code、Trae 的真实使用与全栈项目推广需求，仍存在 6 个核心痛点：

1. **多模型协作需去抽象、重实操，并真正省 Token**：
   - 除 OpenCode 等极少数多 Provider 工具外，大多数 AI 工具（Claude Code / Codex / Antigravity / Trae）无法在单工具内原生跨厂商编排，且各人模型 ID 与订阅各不相同，强行在骨架里做跨 5 厂商配置生成器脆弱且易报错；
   - 现实中最可靠、真跨厂商且零配置的方式是**「按阶段切模型/开新会话 + 仓库文档当共享内存」**（高推理模型规划 → 轻量模型执行 → 严谨/异模型审查 → 低成本验证）；
   - 当前入口指针写着「开工前按序读完 1–8，不可跳过」，会导致新会话/子 Agent 每次全量读完 8 份规约，反而放大 Token 成本。
2. **存量项目升级摩擦大（含 `.agent/` 与已有 `.agents/` 两类老项目）**：
   - `1.0.x/1.1.x` 老项目使用 `.agent/` 目录，升级时缺安全迁移保护；
   - 老项目也可能已存在 `.agents/`（既可能是旧版 AgentKit `1.2.x/1.3.x`，也可能是 Antigravity / OpenCode / 团队自建的 `.agents/rules/`、`workflows/`、`skills/` 等），直接覆盖会冲掉团队私有资产；
   - `--force-core` 会覆盖 `.agents/verification.md` §1.1 的项目自定义验证命令，缺少「一键预览 + 一键无损升级」体验。
3. **存量代码库与新项目初始化缺乏场景化自适应**：
   - 已有业务代码库接入时，无法自动识别技术栈、架构分层、数据库/中间件/UI 特征与真实测试命令，人工对着空白模板填 overlay 门槛高，也缺「存量豁免 + 增量纳管」口径；
   - 新起项目若按单一空白模板一刀切下发，纯后端、CLI/SDK、纯前端、Monorepo 会充斥无关占位条款。
4. **全栈软件工程基础规范不够全面**：
   - 现有 `docs/rules/00–11` 缺少**前端工程规范**、**中间件/缓存/消息队列/外部集成规范**、**API 契约与全栈安全底线**；
   - 既有 `03 软件工程原则` 与 `07 数据库规范` 缺少防 N+1、大表在线 DDL、连接池、并发幂等、AI 禁弱化测试断言等实战硬约束。
5. **Spec / Plan / Checklist / Test-Report 模板与门禁有缺口**：
   - `spec` / `plan` 仍停留在纯文字或粗糙 ASCII 线框图，缺乏高清 **PNG 架构图、时序图、流程图** 规范、渲染辅助与断链门禁；
   - `checklist` / `test-report` 缺少全栈核对维度、分层自动化测试矩阵与审查模型追溯；
   - 门禁脚本 `verify-agent.sh` 漏检 `review-report/R*.md` 子目录；工具映射漏列 OpenCode；`08-git.md` 未豁免骨架初始化/升级提交导致首次装骨架无处挂号。
6. **`LLM-PROMPT.md` 接入不够“一句话傻瓜式”**：
   - 现行 `LLM-PROMPT.md` 需手动复制长文本并手填 `KIT/ROOT/NAME/SLUG`，且残留 `show/agent-kit` 与 `01–11` 旧口径，无法通过发**一句话 Prompt** 让 Agent 自动完成新旧项目的集成或升级。
7. **全栈与 AI 原生场景下的系统安全纵深防御缺位（高危漏洞重灾区）**：
   - 现行 `14-api-and-security.md` 半数篇幅为 API 状态码、分页与时间/金额格式，留给系统安全的仅十余行基础口号，对 AI 编码最高频引入的生产级安全隐患缺乏可执行硬约束：
     - **认证生命周期与会话漏洞**：缺 JWT `alg` 显式白名单、Refresh Token 轮换与重放吊销、Session Fixation 重置、Cookie `HttpOnly+Secure+SameSite` 与 CSRF 联动、OAuth2 `state+PKCE+精确 redirect_uri`、验证码防爆破与防账号枚举；
     - **深层越权、多租户串数据与并发击穿**：缺 DTO 白名单防 ORM 批量赋值（Mass Assignment）提权、批量数组 `ids[]` 与关联外键间接越权（Indirect IDOR）复核、缓存/MQ/搜索/向量库全链路租户隔离，以及余额/库存/权益的原子条件扣减防 TOCTOU 并发双花；
     - **前端打包/SSR 泄密、解析器绕过与密码学误用**：缺 `NEXT_PUBLIC_/VITE_` 禁塞私密密钥、SSR/RSC 禁整表序列化敏感字段、`javascript:` 伪协议与 `next` 站内跳转校验、`postMessage` 显式 `origin` 白名单；缺 Socket/Dialer 层封禁 IPv4/IPv6 内网防 DNS Rebinding 与重定向 SSRF、禁 `eval/pickle/yaml.load`/XXE/ReDoS、SVG/上传 `nosniff` 沙箱；缺强制密码学安全随机源（CSPRNG，禁 `Math.random`/`random` 生码）、AEAD（`AES-GCM`）与常量时间验签（`compare_digest`/`timingSafeEqual`）；
     - **AI / LLM 原生应用安全空白**：缺不可信数据与系统指令隔离（防 Prompt Injection）、Tool/MCP 调用由服务端强注身份（严禁 LLM 自填 `user_id`/`tenant_id`）及高危动作人工确认、RAG 召回级 ACL 权限裁剪、LLM 输出消毒（防间接 XSS 与图片外带）及单户配额熔断（防 Denial of Wallet）；
     - **安全未左移入流程与门禁**：高危鉴权/资金/上传小改动若误走 S 级快通道会绕过威胁审视；`plan/checklist/test-report/code-review` 缺少信任边界核对与越权负向测试强制要求；`verify-agent.sh` 亦未对治理与迭代文档做明文私钥/高危 Token 防泄漏扫描。

---

## 2. 范围

### 2.1 本次要做

- **务实多模型协作与 Token 硬控（文档接力 + 速查样例）**：
  - 修正 4 份入口指针，增加「分阶段/多角色仅按 `.agents/collaboration.md §2` 读最小集」路由条款，立降子会话启动 Token；
  - 完善 `.agents/collaboration.md`（S/M/L 复杂度分档、四角色模型档位画像、失败连败升级、≤80 行 `handoff`、4 句跨工具通用阶段启动短口令）；
  - 在 `docs/rules/11-multi-model-collaboration.md` 补充 **OpenCode (V2) / Antigravity / Codex / Claude Code / Trae** 五工具进阶 Subagent 配置速查样例（供有需要的团队按本机账号自配，不强绑安装器与门禁）。
- **全栈基础工程规范体系（`docs/rules/00–14`，按需单篇加载）**：
  - 新增 `12-frontend-engineering.md`、`13-middleware-and-integration.md`、`14-api-and-security.md`；
  - 深化 `03-engineering-principles.md` 与 `07-database.md`；微调 `01/04/05/08/09/10` 补非 Web 场景、存量纳管、骨架提交豁免与控本联动。
- **Spec / Plan 可视化 PNG 图表规范 + 渲染脚本 + 全栈四文档模板与门禁升级**：
  - M/L 级迭代要求在 `./diagrams/` 生成高清 PNG（业务流程图、架构图、时序图等），S 级微改动可豁免；
  - 提供零依赖辅助渲染脚本 `scripts/render-diagram.sh`（自动探测本机 Chrome/Chromium headless 2x、`mmdc`、`dot`）；
  - 升级 `spec`、`plan`、`checklist`、`test-report`、`handoff` 五份模板与 `code-review` skill；
  - 门禁升级覆盖 `00–14`、`review-report/*.md` 占位检查与 `./diagrams/*.png` 断链拦截。
- **旧骨架与已有 `.agents/` 一键无损升级 + 存量探测 + 新项目场景初始化 + 一句话 Prompt**：
  - 支持 `--upgrade`、`--dry-run`、`--migrate-dot-agent`、`--adopt-agents`、`verification.md §1.1` 保护区自动保活；
  - 支持 `--detect-stack` 零依赖只读探测存量代码库技术栈/分层/DB/中间件/UI/测试命令并生成 overlay 草案（绝不覆盖已有人工 overlay）；
  - 支持 `--profile`（`web-fullstack` / `backend-api` / `frontend` / `cli-lib` / `monorepo`）新项目场景化初始化；
  - 重构 `LLM-PROMPT.md`（并同步 `README.md` 顶部）为「一句话 Prompt + 四分支自驱 Runbook」，配合安装器缺省自动推断 `name/slug`。
- **项目级 `README.md` 图表、用法与一句话 Prompt 同步机制**：
  - 在仓库稳定路径 `docs/assets/` 维护项目级最新架构图、流程图与时序图 PNG，并直接嵌入根 `README.md`；
  - 根 `README.md` 顶部直接给出可一键复制的「一句话用法 Prompt」（覆盖集成/升级 + 日常开工）与全场景用法速查；
  - 在 `templates/core/agents/workflow.md` §6 与 `checklist-template.md` 固化通用规范：后续任何迭代若更新了架构图、时序图或对外用法，归档前须同步更新项目级 `README.md` 及其稳定路径图表。
- **异模型深度审计闭环加固与 S 级微改动合并确认快通道**：
  - 修复安装器状态机断链（`--adopt-agents` / `--migrate-dot-agent` 自动联动核心/指针覆盖；无 `--upgrade` 首装亦强制检测无标记 `.agents/*` 冲突；`--migrate-dot-agent` 自动修正含自定义 MCP 的 `.grok/config.toml` 旧路径；存量探测触发条件解耦至「Overlay 是否缺失」使场景 B/D 均能自动探测栈）；
  - 消除 `verify-agent.sh` 门禁盲区（对齐全套 6 份官方模板真实占位符、拦截 `{{...}}` 模板变量残留、拦截 0 字节 `handoff/review-report` 与 `>80` 行超长 `handoff`、拦截 1.3.0 M/L 级文档删空设计图、消除 `test-report.md` 零 UI 行内反引号举例误杀）；
  - 加固 `render-diagram.sh`（RFC 标准 `file://` URI 编码兼容含 `#/?/%`/空格路径）与 `lib/kit_helper.py`（含空格子目录命令安全加引号），修正本仓 `.agents/architecture.md` 过期描述、`.gitignore` 备份目录忽略与 `.mcp.json` 适用工具说明；
  - 为 **S 级微改动（≤ 2 文件、无架构/接口/库变动）** 增设「`spec + plan + checklist` 合并一次确认」快通道（全流程停顿由 3 次减为「编码前 1 次合并确认 + ⑭ 测试后 1 次确认」2 次），降低微任务落地摩擦。
- **全栈系统安全与纵深防御五层闭环体系（`docs/rules/15-system-security.md` + 流程左移 + 门禁防泄密）**：
  1. **细则层正交扩展（`00–15`）**：新增高密度专篇 `15-system-security.md`（覆盖①认证会话与令牌生命周期、②细粒度授权/防批量赋值/多租户全链路隔离/原子扣减防并发双花、③密码学 CSPRNG/AEAD/常量时间验签与密钥轮换、④禁危险反序列化/防 ReDoS/防 DNS Rebinding SSRF/上传沙箱、⑤AI·LLM 应用防提示词注入/Tool 服务端强注身份/RAG 权限裁剪/防算力耗尽、⑥不可篡改审计/CI 防脚本注入/容器最小权限），并在 `12-frontend-engineering.md` 补齐前端环境变量打包、SSR/RSC 序列化、伪协议跳转与 `postMessage` 安全；按需单篇加载，常驻入口指针行数零膨胀；
  2. **流程与分档护栏层（安全左移）**：在 `.agents/collaboration.md` 与 `workflow.md` 明确——凡触及「认证会话、权限/多租户、资金/额度扣减、外部 URL/文件解析、密码学/密钥、LLM Tool/RAG」的高敏改动**禁止走 S 级快通道**（最低按 M 级执行完整威胁审视与只读审查），且角色命中安全域时必读 `14` + `15`；
  3. **模板、测试与交叉审查层**：`plan-template.md` 增设精简「安全威胁与信任边界核对」；`06-automated-testing.md`、`checklist-template.md`、`test-report-template.md` 与 `code-review/SKILL.md` 强制要求权限/高危写接口补齐**越权拒绝（401/403）、非法入参或并发重放的负向测试断言**；
  4. **存量探测与场景预设层**：`--detect-stack` 自动探测认证组件（JWT / OAuth / NextAuth / Passport / Spring Security 等）与 AI/LLM SDK（OpenAI / Anthropic / LangChain / AI SDK / MCP 等），在生成的 Overlay `constraints.md` 草案中自动关联 `docs/rules/15`；五类 `--profile` 预设同步明确适用与豁免边界；
  5. **门禁防泄密扫描层**：`verify-agent.sh` 纳入 `15-system-security.md`（共 16 份细则），并新增零依赖**高置信度明文私钥与高危凭证特征扫描**（拦截误写入治理/迭代文档的 PEM 私钥、`AKIA*`、`ghp_*`、`github_pat_*`、`sk-proj-*`/`sk-ant-*` 等真实凭证）。

### 2.2 本次明确不做

- **不做跨 5 厂商的自动 Subagent 配置渲染引擎与 `model-routing.json`**（原因：已评审决策——各人 provider/model ID 高度碎片化且厂商 schema 高频变动，强绑进安装器与门禁脆弱且不现实；改用跨工具文档接力 + `docs/rules/11` 速查样例）。
- **不做中心化编排服务或常驻 Daemon**（原因：AgentKit 定位是零运行时依赖的文档/脚本治理骨架）。
- **不为未核实文件标准的工具臆造专有目录**（如不伪造 `.trae/agents/`）。
- **不改变既有三道用户确认门**（⑤ spec、⑦ plan、⑭ 测试通过仍只认用户本人）。

---

## 3. 业务流程、使用时序与用户故事

### 3.1 一句话 Prompt 集成与升级使用时序图

![一句话 Prompt 集成与升级使用时序图](./diagrams/usage-sequence.png)

### 3.2 多模型分层协作与三类接入核心流程图

![多模型协作与全场景接入升级核心流程图](./diagrams/workflow.png)

### 3.3 用户故事

- **作为任意 AI 工具使用者**，我希望在新项目或老项目里只需发**一句话 Prompt**，Agent 就能按 `LLM-PROMPT.md` 自动识别项目状态、推断项目名与技术栈、必要时先向我确认迁移/接管，并把全栈骨架集成或升级到位。
- **作为注重成本与质量的全栈开发者**，我希望无需折腾脆弱的跨厂商调度配置，直接用高推理模型写带 PNG 架构/时序图的 `spec/plan`，切轻量模型按 `plan` 写代码并落 `handoff`，再换严谨/异模型只读审查 `git diff`，既保证工程质量又省下一半以上 Token。
- **作为旧版骨架或已有 `.agents/` 项目的维护者**，我希望升级前能 `--dry-run` 预览，升级后保留我的全部 overlay、`verification.md §1.1` 命令及第三方 `.agents/` 自定义目录（如 `rules/`、`workflows/`、`skills/`），零丢失、零破坏。
- **作为全栈与 AI 应用技术负责人**，我希望骨架能针对 AI 最容易写漏的深层安全风险（如 ORM 批量赋值提权、Refresh Token 未轮换吊销、多租户缓存/向量库串数据、余额并发双花、前端 `NEXT_PUBLIC_` 与 RSC 泄密、DNS Rebinding SSRF、LLM Tool 自填 `user_id` 越权）提供按需加载的硬性规约、设计期威胁边界核对、越权负向单测要求与文档明文密钥门禁拦截，且日常普通样式/内部逻辑开发不增加额外常驻 Token 负担。

---

## 4. 功能需求

| 编号 | 需求描述 | 输入 | 期望输出 | 备注 |
|------|----------|------|----------|------|
| F-01 | **务实多模型分层协作与阶段短口令**：在 `.agents/collaboration.md` 明确四角色能力档位（高推理规划 / 轻量实现 / 严谨只读审查 / 低成本验证）、权限边界、S/M/L 复杂度分档、连败 ≥2 升级条件、≤80 行 `handoff` 与 4 句可直接复制的跨工具接力短口令 | 迭代需求或 Bug | 不依赖任何厂商插件即可在任意工具间切模型/开新会话接棒 | 零配置、零模型 ID 报错 |
| F-02 | **入口指针 Token 控本与工具映射补齐**：4 份入口指针新增「多角色/分阶段会话仅按 `collaboration.md §2` 读最小集」条款；`.agents/README.md` 与 `skills/README.md` 补齐 OpenCode 与各工具发现路径 | 入口指针与核心 README | 子会话启动避免全读 8 份规约，指针仍 ≤ 1 屏 | 配合 `10-context-and-tokens.md` |
| F-03 | **五工具进阶 Subagent 配置速查样例**：在 `docs/rules/11-multi-model-collaboration.md` 给出 OpenCode (V2)、Antigravity、Codex、Claude Code、Trae 的核实配置位置、模型/权限/步数速查样例与避坑说明 | 需在单工具内自配 Subagent 的开发者 | 按本机账号抄 10 行即可用，不强耦合安装器与门禁 | 仅作细则参考 |
| F-04 | **全栈软件工程规范体系（`docs/rules/00–14`）与 `docs/rules/custom/` 三级扩展槽**：新增 `12-frontend-engineering.md`、`13-middleware-and-integration.md`、`14-api-and-security.md`；深化 `02/03/06/07/09` 实战硬条款（结构化可观测、测试隔离防 Flaky、多环境与探针、连接池/防 N+1/在线 DDL、分布式锁/Webhook/魔数、UTC 时间与 Decimal 金额）；新增 Overlay 扩展目录 `docs/rules/custom/`（升级永不覆盖、明确优先级 `constraints > custom > 01–14`、门禁校验非空/无占位/已登记） | 通用工程细则库与项目扩展槽 | 15 份全栈细则（单篇 ~40–60 行）+ 升级零冲突的三级自定义扩展体系，按需单篇加载不涨常驻 Token | `.agents/rules.md` 同步索引与优先级 |
| F-05 | **Spec / Plan 可视化 PNG 图表规范与渲染脚本**：M/L 级迭代在 `./diagrams/` 产出业务流程图、架构图、时序图等 PNG（S 级可豁免）；提供零依赖 `scripts/render-diagram.sh`（自动探测 Chrome headless 2x / `mmdc` / `dot`）；`verify-agent.sh` 校验引用 PNG 存在且非空 | HTML/SVG/Mermaid/DOT 源码与文档 | 高清可读 PNG 内嵌 `spec/plan`，杜绝粗糙线框图与断链 | `diagrams/` 与 `test-report/` 分离 |
| F-06 | **四文档与审查模板全栈级升级**：升级 `spec`、`plan`（补禁改清单 + 图表区）、`checklist`（AC + 异常 + 全栈专项 + 交叉审查/handoff）、`test-report`（分层自动化矩阵 + 回归定位 + 非功能核查 + 零 UI 豁免示例）、`handoff`（≤80 行约束）及 `code-review` skill（审查模型记录 + 视角豁免） | 迭代文档编写与审查阶段 | 开箱承载全栈质量证据与跨模型审查追溯 | 与 `workflow.md` 严格对齐 |
| F-07 | **旧骨架与已有 `.agents/` 一键无损升级**：支持 `--upgrade`、`--dry-run`、`--migrate-dot-agent`（`.agent/` → `.agents/` 备份迁移）、`--adopt-agents`（已有第三方/无标记 `.agents/` 同名核心文件先备份至 `.agents/.backup-<ts>/` 再接管，非受控子目录 `rules/workflows/skills` 只读不动）、`verification.md §1.1` 保护区自动保活 | 旧版 AgentKit 或已有 `.agents/` 仓库 | 一条命令预览并安全升级，业务 overlay、本地命令与第三方目录 0 丢失 | 覆盖 `1.0`–`1.3` 与第三方 `.agents/` |
| F-08 | **存量已有代码库自动识别与增量纳管（`--detect-stack`）**：只读扫描语言/框架/脚本命令/目录分层及 UI/DB/中间件特征，输出「已识别项 / 待确认项」画像；空白 overlay 自动生成定制草案与真实验证命令，已有人工 overlay 绝不覆盖；固化「存量豁免 + 增量纳管」 | 已有业务代码仓 | 通用工程与迭代规范快速映射既有架构，不因历史提交阻断门禁 | 零第三方依赖 `python3` 扫描 |
| F-09 | **新起项目场景化通用初始化（`--profile`）**：支持 `auto` / `web-fullstack` / `backend-api` / `frontend` / `cli-lib` / `monorepo` 预设，按场景裁剪初始 overlay 分层与不适用豁免（零 UI / 无库 / 无中间件） | 空目录或新脚手架 | 新项目初始化即贴合当前场景，无冗余无关占位 | Core 不变量保持统一 |
| F-10 | **`LLM-PROMPT.md` 一句话 Prompt 自驱入口**：顶部提供可一键复制的「一句话 Prompt」（支持本地路径与远端 Git URL），正文为面向 AI 助手的四分支确定性 Runbook；安装器同步支持缺省自动推断 `name/slug` | 开发者发 1 句 Prompt | AI 助手自动完成新旧项目集成/升级、高风险停手确认与门禁验收 | 同步露出于 `README.md` 顶部 |
| F-11 | **门禁升级与漏洞修复（`verify-agent.sh`）**：必检规则扩至 `00–14`（15 份）；修复漏检 `review-report/*.md` 占位标记；新增 `./diagrams/*.png` 断链与空文件拦截；同步更新 `verification.md` §2 判定表 | 目标仓库目录 | 一次性汇总全部不合规项并精准返回 `exit 1` | 保持全版本兼容 |
| F-12 | **项目级 `README.md` 图表、用法与一句话 Prompt 同步**：① 维护项目级稳定图表目录 `docs/assets/{architecture,usage-sequence,workflow,sequence}.png` 并同步嵌入项目根 `README.md`；② 在 `README.md` 顶部直接给出可一键复制的「一句话用法 Prompt」（含新旧项目集成/升级与日常迭代开工）及完整用法速查；③ 在 `workflow.md` §6 与 `checklist-template.md` 固化通用条款：迭代更新架构图/时序图或对外用法时须同步项目级 `README.md` | 最新架构/时序图与使用方式 | 人类与 AI 打开项目根 `README.md` 一屏即可复制一句话 Prompt、看懂最新架构与使用时序，后续迭代不漂移 | 历史 `FEAT-NNN/diagrams/` 保持不可变快照 |
| F-13 | **异模型深度审计闭环加固与 S 级确认快通道**：① 安装器 `--adopt-agents` / `--migrate-dot-agent` 自动开启覆盖并全量检测无标记 `.agents/*` 冲突，存量探测按「Overlay 缺失 + 有代码」触发（覆盖场景 B/D），迁移时自动更新保留 MCP 的 `.grok/config.toml` 旧路径；② `verify-agent.sh` 对齐 6 份模板真实占位符、校验 `.agents/` 与指针 `{{...}}` 变量残留、拦截空 `handoff/review-report` 与 `>80` 行 `handoff`、拦截 1.3.0 M/L 级文档缺图并消除 `test-report.md` 行内代码举例误报；③ `render-diagram.sh` 标准 URI 编码兼容 `#/?/%` 路径、`kit_helper.py` 空格子目录加引号、`.gitignore` 忽略备份目录、校准 `.mcp.json` 说明；④ `workflow.md` / `collaboration.md` / `05` 为 S 级微改动提供「`spec+plan+checklist` 合并一次确认」快通道 | 审计检出的 6 项缺陷与合理性摩擦 | 安装/迁移/接管任意参数组合零断链，空白模板与空报告零漏检，S 级日常小修轻量顺滑 | 100% 兼容 `1.0`–`1.2` 存量迭代目录 |
| F-14 | **全栈系统安全纵深规约（`15-system-security.md`）与五层安全闭环**：① 新增 `docs/rules/15-system-security.md`（覆盖认证会话与令牌生命周期、DTO 防批量赋值与多租户全链路隔离、资金/额度原子扣减防 TOCTOU、密码学 CSPRNG/AEAD/常量时间验签、防 DNS Rebinding SSRF 与解析器/上传沙箱、LLM Prompt Injection/Tool 服务端强注身份/RAG ACL/预算熔断、不可篡改审计与 CI/容器边界）并深化 `12` 前端打包/RSC/跳转安全；② 高敏安全域改动禁走 S 级快通道；③ `plan/checklist/test-report`、`06` 测试细则与 `code-review` skill 固化信任边界核对与越权负向测试要求；④ `--detect-stack` 自动识别认证与 AI SDK 并关联 `15`，五类 `--profile` 同步；⑤ `verify-agent.sh` 扩至 `00–15` 并新增高置信度明文私钥/高危 Token 防泄漏扫描 | 全栈 Web / API / 多租户 / AI 应用开发与审查场景 | 从规划左移、编码实现、负向单测、异模型审查到门禁防泄密形成全栈系统安全闭环，常驻指针零膨胀 | 纯本地 CLI/无服务端项目按顶部声明按需豁免 |

---

## 5. 异常与边界场景

| 编号 | 场景 | 期望行为（含用户可见提示） |
|------|------|----------------------------|
| E-01 | 老项目存在旧 `.agent/` 且无 `.agents/`，直接运行安装/升级 | 拒绝静默建双目录，清晰提示使用 `--migrate-dot-agent` 无损迁移并备份旧 `.agent.bak.<ts>` |
| E-02 | 老项目已有第三方/自建 `.agents/`（无 `agent-kit-core` 头标记或含自定义 `rules/`、`workflows/`、`skills/`） | 第三方子目录完整保留不动；无标记同名核心文件默认拒绝静默覆盖并列出冲突清单，传 `--adopt-agents` 后先整份备份至 `.agents/.backup-<ts>/` 再接管 |
| E-03 | 用户自定义了 `.agents/verification.md` §1.1 后执行 `--upgrade` / `--force-core` | 自动提取保护区（兼容 `1.0`–`1.3` 无标记老文件提取 `### 1.1` 到 `## 2.`）并回填，0 丢失；提取异常时备份 `.bak` 不静默清空 |
| E-04 | 已有项目为混合技术栈 / Monorepo，自动探测无法 100% 确定边界 | 如实标注「已识别项」与「待确认项」，不臆造不存在的目录或命令，交用户确认后再完善 |
| E-05 | 已有项目首次接入，存在大量历史提交（未走 FEAT 编号） | 存量豁免 + 增量纳管：不为历史代码补写旧 FEAT，新需求与新 Bug 按 `FEAT-001` / `BUG-001` 走确认门 |
| E-06 | 已有项目已人工维护完整 overlay，执行升级或探测 | 绝不覆盖人工维护的 overlay，仅输出探测摘要或增量建议 |
| E-07 | `review-report/R01-YYYY-MM-DD.md` 子目录审查报告含未完成占位 | `verify-agent.sh` 扫描子目录并报错 `exit 1`，不漏检 |
| E-08 | `spec.md` / `plan.md` 引用了缺失或为空的 `./diagrams/*.png` | `verify-agent.sh` 精准报错 `exit 1` 拦截断链；S 级微改动不引用或书面豁免不误报 |
| E-09 | 项目首次接入/升级 AgentKit 骨架本身需提交 Git，尚未建 `FEAT-001` | `08-git.md` 显式允许 `chore(agent-kit): 初始化/升级治理骨架` 提交，不产生死锁 |
| E-10 | 轻量模型同错连败 ≥2 次或发现 `plan.md` 架构缺口 | 停手写 `handoff` 升级回高推理 Planner，禁止死循环烧 Token |
| E-11 | 一句话 Prompt 仅给远端 Git URL 或未传 `--name`/`--slug` | Agent 浅克隆至临时目录执行后清理；安装器依次从既有 `AGENTS.md` / `00-*-rules.md` / `package.json` / `pyproject.toml` / `go.mod` / `Cargo.toml` / 目录名自动推断 `name`/`slug` |
| E-12 | 目标机既无 Chrome/Chromium 也无 `mmdc`/`dot` 时调用 `render-diagram.sh` | 退出非零并给出清晰依赖安装指引，不静默生成空文件 |
| E-13 | 存量代码仓已有手写 `AGENTS.md` 或第三方 `.agents/*`，用户按提示运行 `--detect-stack --adopt-agents` 或单独运行 `--migrate-dot-agent`（未显式带 `--upgrade`） | 自动开启受控核心/冲突指针覆盖并生成技术栈探测草案（无 Overlay 时），备份旧文件后一次性写入新指针并通过门禁；无 `--adopt-agents` 首装遇第三方 `.agents/README.md` 亦精准报冲突拒静默混装 |
| E-14 | 原样拷贝未填写的 6 份官方模板、新建 0 字节 `review-report`/`handoff`、`handoff` 超 80 行、残留 `{{PROJECT_NAME}}` 或 1.3.0 M/L 级文档删空设计图 | `verify-agent.sh` 全部精准报错 `exit 1`；技术文档代码块/行内反引号中的占位符说明与 `1.0`–`1.2` 历史迭代文档 0 误报 |
| E-15 | 零 UI 项目的 `test-report.md` 在正文中用行内代码举例提及 `` `test-report/S01-demo.png` `` | `verify-agent.sh` 仅校验截图表格项与真实 Markdown 图片/链接引用，行内说明文字不误报断链 |
| E-16 | `render-diagram.sh` 输入路径或目录名含 `#`、`?`、`%`、空格或中文，或 Monorepo 子目录名含空格 | 标准 `file://` URI 编码正常渲染有效 PNG；子目录验证命令自动安全加引号 |
| E-17 | 改动虽仅 1–2 个文件，但触及登录鉴权、RBAC/多租户隔离、资金/额度扣减、外部 URL/文件解析、密钥密码学或 LLM Tool 调用 | 规约显式禁止降级走 S 级快通道，强制按 M/L 级完成威胁边界核对、加载 `15-system-security.md` 并补充越权/负向安全断言 |
| E-18 | `.agents/*`、入口指针、自定义细则或 `FEAT/BUG` 文档中误写入明文 PEM 私钥或高危云/API 真实凭证（如 `PRIVATE KEY`、`AKIA*`、`ghp_*`、`sk-proj-*`） | `verify-agent.sh` 精准识别并报错 `exit 1` 阻断入库；正常文档占位符（如 `<YOUR_API_KEY>`、`os.environ["API_KEY"]`）0 误报 |
| E-19 | 纯本地 CLI / 通用库项目加载 `00–15` 全栈安全细则 | 按 `15-system-security.md` 顶部适用域自动豁免 Web 会话/Cookie/多租户/RAG 条款，仅执行命令/路径防注入、CSPRNG/密码学、密钥脱敏与供应链安全底线 |
| E-20 | 存量代码仓已使用认证库（如 JWT / NextAuth / Passport / Spring Security）或 AI SDK（如 OpenAI / Anthropic / LangChain / MCP）首次运行 `--detect-stack` | 自动识别安全敏感依赖并在 `.agents/constraints.md` 草案中提示启用 `docs/rules/15-system-security.md` 对应条款 |

---

## 6. 非功能需求

| 维度 | 要求 |
|------|------|
| **Token 成本** | 入口指针保持 ≤ 1 屏；分阶段新会话仅读最小集 + 轻量模型承接 55%+ 实现/验证工作量，中型迭代综合 Token 成本目标降低 **45%–65%**；新增 3 份全栈细则按需加载，不增加常驻上下文 |
| **升级兼容性** | `1.0.x` / `1.1.x` / `1.2.x` / `1.3.x` 及第三方 `.agents/` 存量仓均可 `--dry-run` 预览后一键安全升级；既有业务 overlay 与验证命令 **0 丢失** |
| **零运行时依赖** | 全部脚本仅依赖 POSIX `bash`、常见 coreutils 与系统自带 `python3`（`render-diagram.sh` 仅按需调用本机已有浏览器或绘图 CLI） |
| **单一事实源与简洁性** | 规约正文只存 `.agents/`；不引入脆弱的跨厂商 Subagent 生成器；安全红线严禁明文密钥入库 |
| **系统安全纵深与零常驻膨胀** | `15-system-security.md` 独立成篇控制在 ~55–65 行高密度条文，按风险域单篇触发，4 份入口指针行数零增加；门禁明文密钥扫描零外部依赖、零正常文档误报 |

---

## 7. 验收标准

- [ ] **AC-01（务实多模型协作与省 Token）**：4 份入口指针明确“多角色/分阶段按最小集加载”且 ≤ 1 屏；`.agents/collaboration.md` 完整定义 S/M/L 分档、四角色档位与权限、连败升级、≤80 行 handoff 与 4 句跨工具接力短口令；`docs/rules/11` 提供五工具（OpenCode/Antigravity/Codex/Claude/Trae）进阶 Subagent 配置速查样例。
- [ ] **AC-02（全栈基础规范 `00–14` 与 `docs/rules/custom/` 扩展槽就绪）**：新增 `12/13/14`，深化 `02/03/06/07/09` 高密度实战条款，落地 `docs/rules/custom/README.md` Overlay 扩展槽与覆盖优先级；`.agents/rules.md` 同步索引，`verify-agent.sh` 覆盖 `00–14`（15 份）及 `docs/rules/custom/*.md` 非空/占位/索引校验，且 `--upgrade` 永不覆盖 `custom/`。
- [ ] **AC-03（PNG 图表规范、渲染脚本与断链门禁）**：`spec-template.md` 与 `plan-template.md` 明确 M/L 级迭代在 `./diagrams/` 产出 PNG 图表（S 级可豁免）；`scripts/render-diagram.sh` 实测可将样例 HTML 渲染为有效非空 PNG；`verify-agent.sh` 对 `./diagrams/*.png` 断链/空文件返回 `exit 1`，有效 PNG 返回 `0`。
- [ ] **AC-04（四文档与审查模板全栈级升级）**：`spec/plan/checklist/test-report/handoff` 五模板与 `code-review` skill 完成升级（含禁改清单、全栈专项核对、分层测试执行矩阵、回归定位、审查模型记录、零 UI 豁免示例）；`verify-agent.sh` 准确拦截 `review-report/R*.md` 子目录占位符。
- [ ] **AC-05（旧骨架与已有 `.agents/` 一键无损升级）**：在模拟的 `1.1.0`（`.agent/`）、`1.2.0`（旧版 `.agents/` + 自定义 `verification.md §1.1`）与第三方 `.agents/`（含自定义 `rules/`、`workflows/`、`skills/` 与无标记 `README.md`）三类仓库上实测 `--upgrade --dry-run` / `--migrate-dot-agent` / `--adopt-agents`，原有业务 overlay、验证命令与第三方目录全部 0 丢失且过门禁。
- [ ] **AC-06（存量代码库自动探测接入）**：在模拟的 Node/TS 全栈仓（含 React/Prisma/Redis）与 Python API 仓中运行 `--detect-stack` 接入，准确识别技术栈/DB/中间件/UI/测试命令、生成 overlay 草案且不覆盖已有人工 overlay，门禁退出码 `0`。
- [ ] **AC-07（新项目多场景初始化）**：在空仓中分别用 `--profile web-fullstack`、`backend-api`、`frontend`、`cli-lib`、`monorepo` 初始化，生成的 overlay 分层与不适用豁免贴合所选场景且一次过门禁。
- [ ] **AC-08（一句话 Prompt 自驱入口与缺省推断）**：`LLM-PROMPT.md` 与 `README.md` 顶部提供可直接复制的「一句话 Prompt」与四分支 Runbook（清除 `show/agent-kit` 与旧 `01–11` 残留）；安装器在不传 `--name`/`--slug` 时能自动准确推断并完成初始化/升级。
- [ ] **AC-09（本仓自升级闭环）**：用新版 `install-agent-kit.sh --upgrade` 同步升级 AgentKit 本仓自身（保留本仓 `.agents/` overlay 与 `verification.md §1.1`），本仓 `bash scripts/verify-agent.sh` 与 `bash -n` 全部退出码 `0`。
- [ ] **AC-10（项目级 `README.md` 图表、用法与一句话 Prompt 同步）**：项目根 `README.md` 顶部提供可直接复制的「一句话用法 Prompt」（新旧项目集成/升级 + 日常迭代开工），同步更新完整用法说明并内嵌最新 `docs/assets/{architecture,usage-sequence,workflow,sequence}.png` 且全部图片存在非空、无断链；`templates/core/agents/workflow.md` §6 与 `checklist-template.md` 已固化「架构图/时序图与用法变更须同步项目级 `README.md`」规范。
- [ ] **AC-11（异模型审计缺陷闭环与 S 级确认快通道）**：① `--detect-stack --adopt-agents`（不带 `--upgrade`）、单独 `--migrate-dot-agent`、首装遇第三方 `.agents/README.md` 及场景 D 存量业务仓自动栈探测实测全部闭环无断链，含自定义 MCP 的旧 `.grok/config.toml` 在迁移时自动更新为 `.agents/skills`；② `verify-agent.sh` 精准拦截原样未填的 6 份官方模板、0 字节 `handoff/review-report`、`>80` 行 `handoff`、`.agents/` 与指针中的 `{{...}}` 变量残留及 1.3.0 M/L 级无图文档，且对零 UI `test-report.md` 行内反引号举例与 `1.0`–`1.2` 历史迭代 0 误报；③ `render-diagram.sh` 实测支持含 `#`+空格路径渲染，`workflow.md` / `collaboration.md` / `05` 已落地 S 级「`spec+plan+checklist` 合并一次确认」快通道，`.agents/architecture.md`、`.gitignore` 与 `.mcp.json` 说明已校准。
- [ ] **AC-12（全栈系统安全纵深规约 `15-system-security.md` 与五层安全闭环）**：① `docs/rules/15-system-security.md`（覆盖认证会话生命周期、DTO 防批量赋值与多租户全链路隔离、并发原子扣减、密码学 CSPRNG/AEAD/常量时间验签、防 DNS Rebinding SSRF 与解析器/上传沙箱、LLM Prompt Injection/Tool 服务端强注身份/RAG ACL/预算熔断、不可篡改审计与 CI/容器边界）及 `12` 前端安全补强落地，`.agents/rules.md` 与指针同步至 `00–15` 且指针仍 ≤ 1 屏；② `collaboration.md` 与 `workflow.md` 固化高敏安全改动禁走 S 级快通道；③ `plan/checklist/test-report` 模板、`06` 测试细则与 `code-review` skill 补齐信任边界核对与越权负向测试要求；④ `--detect-stack` 能识别常见认证与 AI SDK 并写入 Overlay 草案，五类 `--profile` 同步；⑤ `verify-agent.sh` 覆盖 `00–15`（16 份）且能精准拦截治理/迭代文档中的高置信度明文私钥与 API 凭证（`exit 1`），正常文档占位符 `0` 误报。

---

## 8. 影响面评估

| 维度 | 影响 |
|------|------|
| 涉及入口 | `install-agent-kit.sh`、`templates/core/scripts/{verify-agent,render-diagram}.sh`、4 份适配器指针、`LLM-PROMPT.md`、`README.md` |
| 涉及模板 | `templates/core/`（`.agents/`、`docs/rules/00–14`、`docs/templates/`）、`templates/overlay/`（新增 `profiles/`）、`templates/optional/skills/code-review/` |
| 兼容性风险 | 低（全部旧版仓库与第三方 `.agents/` 均有 `--dry-run`、默认拒覆与自动备份保底，无静默破坏路径） |

---

## 9. 已拍板决策记录

| 编号 | 决策项 | 最终结论 |
|------|--------|----------|
| D-01 | 多模型协作落地深度 | **务实收敛：跨工具文档接力 + 入口指针控本 + `docs/rules/11` 五工具 Subagent 速查样例**（砍掉 `model-routing.json` 与五厂商专有配置渲染器） |
| D-02 | PNG 图表辅助能力 | **随套件提供零依赖 `scripts/render-diagram.sh`**（自动探测 Chrome headless 2x / `mmdc` / `dot`）+ 门禁 `./diagrams/*.png` 断链校验 |
| D-03 | 版本与分支节奏 | **在当前 `feat/FEAT-001-multi-model-collaboration` 一次收敛落地（`1.3.0`）** |
| D-04 | `verification.md §1.1` 保活方式 | **单文件内加 `<!-- agent-kit-local:start/end -->` 自动回填**（兼容 `1.0`–`1.3` 无标记老文件提取） |
| D-05 | 存量项目自动探测方式 | **安装器内建零依赖 `python3` 静态探测 + `LLM-PROMPT.md` 引导确认细化** |
| D-06 | 全栈系统安全规约架构落点 | **已拍板采用方案 A：「`15-system-security.md` 独立成篇（扩至 `00–15`）+ 五层安全闭环联动」**——与 `14`（API 契约与基础边界）职责正交解耦，按安全风险命中单篇打开（常驻指针零行增长），同步打通高敏禁降级 S 级、模板威胁核对、越权负向单测、认证/AI SDK 自动探测与 `verify-agent.sh` 明文凭证防泄漏门禁 |

---

## 确认记录

| 日期 | 确认人 | 结论 | 备注 |
|------|--------|------|------|
| 2026-12-19 | 用户 | ✅ 确认通过 | 确认收敛版 spec，放行进入编码实施 |
| 2026-12-19 | 用户 | ✅ 确认方案 A | 确认补充全栈系统安全纵深规约 `15-system-security.md` 与五层安全闭环方案（F-14 / AC-12） |
