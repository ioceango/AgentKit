# Plan：全栈工程规范升级、务实多模型协作、PNG 图表化与新旧项目一键适配

> 迭代号：`FEAT-001-multi-model-collaboration` · 关联分支：`feat/FEAT-001-multi-model-collaboration`  
> 对应 Spec：[`./spec.md`](./spec.md) · 目标版本：`1.3.0`  
> 说明：已按务实收敛决策去除 `model-routing.json` 与 5 厂商 Subagent 配置生成器；**获最终确认后即按 §6 顺序进入编码与回归验证**。

## 基本信息

| 项 | 内容 |
|----|------|
| 迭代号 | `FEAT-001-multi-model-collaboration` |
| 关联分支 | `feat/FEAT-001-multi-model-collaboration` |
| 对应 Spec | `./spec.md` |
| 预估工作量 | 全栈细则与四文档模板 1 天 + 渲染脚本与门禁 0.5 天 + 安装升级/探测引擎与回归验证 1 天 |
| 确认状态 | ✅ 已确认（用户确认，2026-12-19） |

---

## 1. 方案概述

回归 AgentKit「**零运行时依赖、跨工具不过期、单一事实源**」的本质，将整套能力收敛为 **三层清晰结构**：
1. **Core 全栈工程、纵深系统安全与务实协作层**（`templates/core/`）：把通用细则扩充至全栈 `00–15`（新增 `12` 前端、`13` 中间件、`14` API 契约与基础安全、**`15` 全栈系统安全与纵深防御**，深化 `02/03/06/07/09`），按需单篇加载不膨胀常驻 Token；多模型协作采用**「按阶段最小上下文 + 仓库文档状态机接力 + 4 句通用短口令」**（高敏安全改动禁走 S 级快通道），并在 `docs/rules/11` 提供五工具进阶 Subagent 速查样例；同步升级全栈四文档模板（含安全威胁与信任边界核对、越权负向测试要求）、提供 `scripts/render-diagram.sh` 并强化 `scripts/verify-agent.sh`（覆盖 `00–15`、6 模板占位、`review-report/`、`./diagrams/*.png` 断链与**高置信度明文私钥/高危凭证防泄漏扫描**）。
2. **Overlay 私有边界与全场景适配层**（`templates/overlay/`）：支持 `--detect-stack` 零依赖只读探测存量代码库生成 overlay 草案、支持 `--profile` 为新起项目裁剪初始分层与豁免、支持 `verification.md §1.1` 保护区自动保活，并在安装器内完整兼容旧 `.agent/`、旧版 AgentKit `.agents/` 与第三方/团队自建 `.agents/`。
3. **一句话 Prompt 自驱入口与薄路标层**（`LLM-PROMPT.md` + `templates/adapters/`）：修正入口指针“全读 1–8”与按角色最小集的冲突并补齐 OpenCode 映射；重构 `LLM-PROMPT.md` 为「顶部一句话 Prompt + 四分支确定性 Runbook」，配合安装器缺省自动推断 `name/slug`，做到新旧项目发一句话即可集成或升级。

### 备选方案对比

| 维度 | 方案 A（已采用） | 方案 B（已否决） | 取舍理由 |
|------|-----------------|-----------------|----------|
| **多模型协作落法** | 文档状态机接力 + 入口最小集控本 + 4 句阶段短口令 + 细则 11 五工具速查样例 | 安装器内置 `model-routing.json` + 5 厂商 17 个专有 Subagent 模板渲染器 | B 受限于各人模型 ID 碎片化、厂商 schema 高频变动及跨厂商墙，维护重且易报错；A 零依赖、真跨厂商、人人立即可用 |
| **`verification.md §1.1` 保护** | 单文件内加 `<!-- agent-kit-local:start/end -->` 升级自动回填（兼容 1.0–1.3 老文件） | 拆出独立 overlay `.agents/verification-commands.md` | A 对存量仓文件数零变化，升级体验最平滑 |
| **已有第三方 `.agents/` 兼容** | 检查 `agent-kit-core` 头标记：第三方子目录只读不动，无标记同名文件默认拒覆，传 `--adopt-agents` 先整份备份再接管 | 直接 `--force-core` 强行覆盖 | A 彻底杜绝冲掉 Antigravity/团队既有规则与工作流 |
| **PNG 图表生成** | 随套件提供零依赖 `scripts/render-diagram.sh`（Chrome headless 2x / `mmdc` / `dot` 自动探测）+ 门禁防断链 | 仅文字规范不提供渲染脚本 | A 开箱产出高清晰度中文 PNG，同时不引入任何 npm/pip 强依赖 |
| **全栈系统安全架构落点** | 新增独立专篇 `docs/rules/15-system-security.md`（扩至 `00–15` 共 16 份）+ 流程禁降级 S 级 + 模板信任边界核对 + 认证/AI SDK 自动探测 + 门禁明文密钥拦截 | 不新增编号，将系统安全条款拆散塞入既有 `12/13/14/09` | B 使 `14` 膨胀至百行且与普通分页/精度契约混杂，审查需跨读 4 篇；A 职责正交、常驻指针 0 行增长、按安全风险精准单篇加载 |

---

## 2. 三层收敛架构与核心运行流

![AgentKit 三层收敛架构图](./diagrams/architecture.png)

```
Layer 1 · Core 全栈规约与脚本（templates/core/，跨项目、零模型名硬编码）
  ├── .agents/（8 份执行口：README / workflow / rules / collaboration / verification / skills/README 等）
  ├── docs/rules/00–15（16 份全栈与纵深安全细则，按需单篇打开；11 含五工具 Subagent 进阶速查样例）
  ├── docs/templates/（升级版全栈 spec / plan / checklist / test-report / handoff，含信任边界核对与负向测试）
  └── scripts/（verify-agent.sh 含 00–15·6 模板占位·图表断链·明文密钥拦截 + render-diagram.sh PNG 渲染）
        │
Layer 2 · Overlay 私有边界与场景适配（templates/overlay/，升级永不覆盖）
  ├── .agents/{constraints,architecture,design}.md（--detect-stack 存量草案 / --profile 新项目预设）
  ├── .agents/verification.md §1.1（<!-- agent-kit-local:start/end --> 升级自动回填）
  └── 存量安全兼容（.agent/ --migrate-dot-agent 迁移；第三方 .agents/ 子目录保留 + --adopt-agents 备份接管）
        │
Layer 3 · 薄入口、通用 Skills 与仓库状态机（跨工具零配置接力）
  ├── 入口纯路标（AGENTS.md / CLAUDE.md / .grok/rules / .trae/rules — 含 OpenCode & 按阶段最小集路由）
  ├── 通用 Skills（.agents/skills/code-review — 记审查模型 + 全栈视角 + 不适用豁免）
  ├── 一句话 Prompt 自驱入口（LLM-PROMPT.md + README.md 顶部）
  └── 编号目录状态机（FEAT/BUG 四文档 + diagrams/*.png + handoff-* + review-report/R* + test-report/S01*）
```

### 2.1 多模型务实协作与全场景接入流程

![AgentKit 多模型分层协作与全场景接入升级流程图](./diagrams/workflow.png)

![AgentKit 多模型协作与确认门核心调用时序图](./diagrams/sequence.png)

**日常落地方式（零配置、真跨厂商、极度具体）**：
1. **规划阶段（高推理模型，如 Opus / Gemini Pro / GPT High）**：
   - 启动口令：`角色：Planner @ <FEAT/BUG-NNN>。按 .agents/collaboration.md §2 加载最小上下文，产出 spec.md（含业务流 PNG）；确认后再产 plan.md（含架构/时序 PNG 与禁改清单）和 checklist.md，禁止改业务代码。`
   - **停在硬性确认门 ⑤（spec）与 ⑦（plan）**。
2. **实现阶段（轻量高性价比模型，如 Flash / Sonnet / Codex low）**：
   - 新开干净会话，启动口令：`角色：Implementer @ <FEAT/BUG-NNN>。仅按 .agents/collaboration.md §2 读当前 spec/plan/checklist 与命中细则，在编号分支实现代码、勾选 checklist 并写 ≤80 行 handoff。禁止改 spec 结论；同错连败 2 次立即停手写 handoff 升级回 Planner。`
3. **交叉审查阶段（严谨/优先异厂商模型）**：
   - 新开只读会话，启动口令：`角色：Reviewer @ <FEAT/BUG-NNN>。只审不改，按 .agents/skills/code-review/SKILL.md 仅基于 git diff、checklist 与命中细则审查，落盘 review-report/R<NN>-<日期>.md 并记录本实例模型名。`
4. **验证阶段（低成本命令驱动模型）**：
   - 启动口令：`角色：Verifier @ <FEAT/BUG-NNN>。仅读 verification.md §1.1 与 checklist，依次执行 verify-agent.sh 与分层测试命令，按真实退出码填写 test-report.md（含截图或零 UI 豁免）。`
   - **停在硬性确认门 ⑭（用户确认测试通过）** → `--no-ff` 合入 `develop` → 提醒用户提 PR 至 `main`。
5. **S 级微改动（≤ 2 文件、无架构变动，且非安全高敏域）**：直接单模型（轻量档）完成，免拆四角色、免画 PNG 图表，且可将精简版 `spec.md + plan.md + checklist.md` **合并为编码前 1 次确认**（全流程仅编码前 + ⑭ 测试后共 2 次停顿）；**安全红线例外**：凡触及认证会话、权限/多租户、资金/额度扣减、外部 URL/文件解析、密钥密码学或 LLM Tool/RAG 的改动，禁止走 S 级快通道，强制按 M/L 级走完整威胁审视并加载 `docs/rules/15-system-security.md`。

---

## 3. Token 成本控制落地细节

| 控本杠杆 | 具体实现 | 预期收益 |
|----------|----------|----------|
| **① 消除入口指针全读冲突** | 4 份 `templates/adapters/*.md` 必读清单下加路由句：「分阶段/多角色会话仅按 `.agents/collaboration.md §2` 加载本角色最小集，不得全量读完 1–8」 | 新会话/子 Agent 启动上下文降 **50%+** |
| **② 全栈细则按需单篇打开** | `docs/rules/00–14` 全部按任务命中单篇打开；`.agents/rules.md` 仅增 3 行索引表，入口指针体积零增长 | 覆盖全栈能力但常驻 Token 零膨胀 |
| **③ 高低模型分层消化工作量** | 强推理只做 ~15% 的规划与关键审查；~70% 的实现、样板、单测、门禁验证交由轻量模型在干净上下文中执行 | 中型迭代综合成本目标降 **45%–65%** |
| **④ 精简 Handoff 与连败熔断** | `handoff-template.md` 明确 ≤ 80 行只写 `path:line` 与退出码；规约规定轻量模型同错连败 ≥ 2 次即停手升级，防空转烧额度 | 避免长日志在多轮对话中重复计费 |
| **⑤ S 级快通道** | `collaboration.md` 与 `spec/plan` 模板均内置 S/M/L 复杂度分档，S 级直做免编排、免画图 | 消除微任务固定开销 |

---

## 4. 核心子系统技术设计

### 4.1 全栈基础工程与纵深安全规范体系（`docs/rules/00–15`）

| 编号 | 文件 | 变更 | 核心可判定准则（每份精炼 ~30–65 行） |
|------|------|------|---------------------------------------|
| **01** | `01-code-standards.md` | 微调 | L14–15 加「（存在前后端分层时）」条件修饰，兼容纯 CLI/SDK |
| **03** | `03-engineering-principles.md` | **深化** | 保留 SRP/显式失败/YAGNI/配置分离/事务边界 + 增 **SOLID 关键判定、并发与幂等（状态机/乐观锁）、可观测性三支柱、向后兼容演进、AI 编码反模式红线（禁弱化测试断言凑通过 / 禁静默吞错或写假桩 / 禁臆造未核实第三方 API）** |
| **04** | `04-layering-and-patterns.md` | 微调 | 增 CLI/SDK（`CLI/公开 API → 核心引擎 → 适配/IO`）与 Monorepo（`apps → packages`，禁循环依赖）拓扑 |
| **05** | `05-iteration.md` | 微调 | 增存量代码库首次接入的「存量豁免 + 增量纳管」口径、S/M/L 复杂度分档与高敏安全域禁走 S 级护栏 |
| **06** | `06-automated-testing.md` | **深化** | 测试隔离防 Flaky + 权限/多租户/高危写接口**强制包含至少 1 条越权拒绝（401/403）、非法入参或重放并发的负向安全断言** |
| **07** | `07-database.md` | **深化** | 保留事务/完整性/注释/迁移/隔离 + 增 **连接池上限与超时、严禁 N+1 与无分页 `SELECT *`、索引最左前缀与慢查询排查、大表在线 DDL 防锁表、软删除与唯一约束处理、读写分离一致性、无持久库项目整体豁免声明** |
| **08** | `08-git.md` | 微调 | 显式豁免 `chore(agent-kit): 初始化/升级治理骨架` 提交（解除首装死锁）；补多会话 `git worktree` 并行提示 |
| **09** | `09-deployment.md` | 微调 | 增纯 CLI/库按版本发包适用说明、多环境隔离与探针 |
| **10** | `10-context-and-tokens.md` | 微调 | 联动分阶段最小上下文、模型分级降本与子会话隔离大输出 |
| **11** | `11-multi-model-collaboration.md` | 升级 | 聚焦跨工具文档接力 + 4 句标准短口令 + S/M/L 分档；附 **OpenCode (V2) / Antigravity / Codex / Claude Code / Trae** 进阶 Subagent 速查样例（不强绑安装器） |
| **12** | `12-frontend-engineering.md` | **新增+安全补强** | 组件/状态分层、唯一 HTTP 客户端、SSR 一致性、性能/CWV、四态与 ErrorBoundary；**前端纵深安全**（富文本白名单消毒、`NEXT_PUBLIC_/VITE_` 禁含私密密钥 & 生产禁裸露 `.map`、SSR/RSC 传客户端前必做 DTO 敏感字段裁剪、禁 `javascript:/data:` 伪协议与站内 `next` 相对路径校验、`postMessage` 显式 `event.origin` 白名单） |
| **13** | `13-middleware-and-integration.md` | **新增** | Redis 缓存（命名空间+版本、TTL+随机抖动防雪崩、防穿透击穿、Cache-Aside、禁大 Key/事务内写缓存）；MQ 与异步任务（消费幂等键、退避上限+DLQ、Transactional Outbox、仅传 ID）；对象存储与外部 HTTP/AI API（超时/熔断/限流/出事务/短时签名 URL 禁持久化/降级）；无中间件豁免 |
| **14** | `14-api-and-security.md` | **新增** | REST/RPC 契约、统一错误体与可重试标识、UTC 时间与整数/Decimal 金额精度、分页过滤、写接口 `Idempotency-Key`、向后兼容演进；接口级 OWASP 基线（服务端身份与对象级授权、参数化防注入、基础 SSRF/路径防护、速率限制、CORS/CSP） |
| **15** | `15-system-security.md` | **新增（方案 A）** | **全栈系统安全与纵深防御（6 大域，~60 行）**：① 认证会话与令牌生命周期（JWT 锁 `alg`+`iss/aud/exp`、Refresh 轮换+重放吊销、改密/封禁即时失效、Cookie `HttpOnly+Secure+SameSite`+CSRF、OAuth2 `state+PKCE+精确 redirect_uri`、验证码限次作废与防枚举）；② 细粒度授权、多租户全链路与防并发双花（入参 DTO 白名单禁 Mass Assignment、批量 `ids[]` 与外键关联归属复核、DB/缓存/MQ/搜索/向量库/对象存储全链路 `tenant_id` 隔离、余额/库存单条原子条件更新防 TOCTOU）；③ 密码学与密钥（强制 CSPRNG 禁 `Math.random`/`random` 生码、AEAD `AES-256-GCM`、常量时间验签 `compare_digest`/`timingSafeEqual`、密钥可轮换）；④ 深层解析器、防绕过 SSRF 与文件沙箱（Dialer 层锁解析 IP 禁跨网段重定向并封 IPv4/IPv6 私网·环回·元数据防 DNS Rebinding、禁 `eval/pickle/yaml.load`/XXE/ReDoS、上传 `nosniff`+SVG 禁内联或独立静态域）；⑤ AI/LLM 应用安全（指令与不可信数据隔离防 Prompt Injection、Tool/MCP 身份服务端强注禁信模型自填 `user_id`+高危人工确认、RAG 召回级 ACL+输出消毒、单户并发与 `max_tokens` 熔断防算力耗尽）；⑥ 不可篡改审计、CI 防 `${{ }}` 脚本注入与容器非 `root` 边界（顶部含纯本地 CLI/无服务端按需豁免） |

### 4.2 PNG 图表规范与 `scripts/render-diagram.sh`

- **目录与职责**：编号目录下 `./diagrams/` 存放设计与评审 PNG（与 `./test-report/S01-*.png` 验收截图严格分离）：
  - `spec.md`（M/L 级）：业务流程图 / 状态流转图 / 使用时序图；
  - `plan.md`（M/L 级）：系统架构图（`architecture.png`）、核心调用时序图（`sequence.png`）、执行/数据流程图（`workflow.png`）；
  - S 级微改动显式标注「S 级微改动豁免图表」。
- **`templates/core/scripts/render-diagram.sh`**（零第三方强依赖，安装随 core 落盘）：
  - 用法：`bash scripts/render-diagram.sh --input <src.html|svg|mmd|dot> --output <dest.png> [--width 1600] [--height 1100] [--scale 2]`
  - 渲染引擎自动探测优先级：
    1. `.html` / `.svg` → 本机 Google Chrome / Chromium / Edge headless 2x Retina 截图（支持 `--window-size` 与 `--force-device-scale-factor`，中文排版清晰无乱码）；
    2. `.mmd` / `.mermaid` → 检测本机 `mmdc`（Mermaid CLI）；
    3. `.dot` / `.gv` → 检测本机 `dot`（Graphviz）；
    4. 未检测到对应渲染器时明确报错并打印安装建议，绝不产生 0 字节空文件；成功后校验输出文件非空且为 PNG 文件头（`\x89PNG`）。

### 4.3 全栈四文档模板与 `code-review` 升级

- **`spec-template.md`**：增「关联分支」「复杂度分档（S/M/L，注明安全高敏域禁降 S 级）」「适用域声明（UI/DB/中间件/安全与 AI）」「业务流程图与使用时序图（`./diagrams/*.png`）专节」。
- **`plan-template.md`**：补齐 `workflow.md` 要求的「禁改清单」，新增「架构图/时序图/流程图（`./diagrams/*.png`）专节」「数据库/中间件/API 契约与兼容演进专节」及**「安全威胁与信任边界核对（`docs/rules/15` 四问：身份与多租户归属 / DTO 白名单与外部输入沙箱 / 并发原子扣减与防重放 / 密钥脱敏与审计日志）」**。
- **`checklist-template.md`**：5 大块一一对应——① 功能验收（AC）；② 异常与边界（E-0X）；③ **全栈专项核对**（PNG 图表、前端与打包安全、API 契约、**系统安全纵深 `docs/rules/15` & 越权负向测试**、数据库、中间件与外部集成、日志与配置脱敏，不适用项填豁免理由）；④ **多模型协作与交叉审查**（`review-report/` 无阻塞项 + `handoff` 无占位）；⑤ 文档与配置样例同步。
- **`test-report-template.md`**：① 元信息（含执行角色/模型、关联 `review-report/`）；② 环境与 Mock 范围；③ **分层自动化执行矩阵**；④ 编号截图（含零 UI 豁免标准写法）与 `./diagrams/*.png` 核对；⑤ AC 对照与回归用例 `path:line`（含越权拒绝/非法入参等负向安全测试证据）；⑥ 非功能与纵深安全核查摘要；⑦ 遗留风险与真实结论。
- **`code-review/SKILL.md` & `review-report-template.md`**：增「审查角色与模型」审计栏，在架构、后端安全、前端与横切视角补齐 Mass Assignment、Refresh 轮换、多租户缓存/向量库隔离、TOCTOU 并发扣减、DNS Rebinding SSRF、前端 `NEXT_PUBLIC_`/RSC 泄密与 LLM Tool 越权检查信号。

### 4.4 `install-agent-kit.sh` 一键升级、已有 `.agents/` 兼容、自动探测与场景预设

保持全部既有参数 100% 向后兼容，新增以下核心能力（仅依赖 `bash` + 系统 `python3`）：

| 参数 | 行为说明 |
|------|----------|
| **缺省 `--name` / `--slug` 自动推断** | 未传 `--name`/`--slug` 时，依次从既有 `AGENTS.md`、`00-*-rules.md`、`package.json`、`pyproject.toml`、`go.mod`、`Cargo.toml` 或目标目录名自动推导并规范化为小写短横线 `slug`（无法合法化时再明确提示传入） |
| `--dry-run` | 仅打印检测到的存量形态、版本变化（`<old> -> <new>`）与逐文件 `write / skip / preserve / migrate / conflict` 计划，绝不写磁盘 |
| `--upgrade` | 一键升级入口：自动开启 `--force-core`，识别老仓形态（旧 `.agent/` / 旧版 AgentKit `.agents/` / 第三方 `.agents/`），自动保留 overlay 与 `verification.md §1.1`，刷新已安装组件并执行门禁 |
| `--migrate-dot-agent` | 遇到旧 `.agent/` 且无 `.agents/` 时：未传此参数则拒绝静默建双目录并输出迁移命令；传入后将旧 overlay（`constraints`/`architecture`/`design`/`skills`）无损迁入 `.agents/`，旧目录重命名为 `.agent.bak.<ts>` |
| `--adopt-agents` | 遇到第三方/自建 `.agents/` 时：非受控子目录（`rules/`、`workflows/`、`skills/` 等）始终只读不动；同名核心文件若缺少 `<!-- agent-kit-core: ... -->` 头标记，默认拒绝覆盖并列冲突清单；传入 `--adopt-agents` 后先整份备份至 `.agents/.backup-<ts>/` 再写入新版 core 并打印合并指引 |
| `--detect-stack` | 首次接入已有业务代码仓时自动启用（也可显式指定）：只读扫描技术栈/框架/包管理/测试构建命令/目录分层/UI/DB/中间件特征，打印「已识别项 / 待确认项」画像；若 overlay 为全新首次生成，自动注入定制草案与真实 §1.1 命令；**绝不覆盖已有人工 overlay** |
| `--profile <preset>` | 新项目场景化预设：`auto`（默认）\| `web-fullstack` \| `backend-api` \| `frontend` \| `cli-lib` \| `monorepo`，按场景选用 `templates/overlay/profiles/<preset>/` 生成初始 overlay 与合理豁免 |
| **`verification.md §1.1` 自动保活** | 在 `templates/core/agents/verification.md` §1.1 包裹 `<!-- agent-kit-local:start -->` ... `<!-- agent-kit-local:end -->`；`--force-core` / `--upgrade` 写入前优先提取保护区，兼容老版本提取 `### 1.1` 至 `## 2.` 原文并回填（异常时先备份 `.bak`） |

### 4.5 `verify-agent.sh` 校验升级

1. `REQUIRED_RULES` 扩充至 **`00–15`（16 份非空就绪）**，并对 `.agents/*` 与工具入口指针增加未替换模板变量 `{{PROJECT_NAME|PROJECT_SLUG|KIT_VERSION|MCP_CLI}}` 残留检查（剥离代码块与行内反引号防文档说明误报）。
2. 修复 `check_iteration_dir` 漏检与模板占位脱节：`PLACEHOLDER_PATTERNS` 全面覆盖 6 份官方模板真实占位符；同时检查 `"$dir"/handoff-*.md`、`"$dir"/review*.md` 与 `"$dir"/review-report/*.md` **非空**、无占位，并校验 `handoff-*.md` **≤ 80 行**。
3. **新增 `./diagrams/*.png` 与 `./test-report/S*.png` 防断链及 M/L 级缺图校验**：解析 `spec.md`/`plan.md` 图片引用校验存在且非空，对显式声明 `复杂度分档 | M/L` 且无图片又无书面豁免的 1.3.0 文档报错；`check_test_screenshots` 仅提取表格行引用与 Markdown 图片/链接语法，消除零 UI 报告正文行内反引号举例误报。
4. **新增治理与迭代文档高置信度明文私钥/高危凭证防泄漏扫描（`check_secret_leaks`）**：零依赖扫描 `.agents/*`、入口指针、`docs/rules/custom/*.md` 及 `docs/features|bug-fix/**.md` 是否误写入 PEM 私钥头（`-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----`）、AWS AK（`AKIA[0-9A-Z]{16}`）、GitHub PAT（`ghp_[A-Za-z0-9]{36}` / `github_pat_[A-Za-z0-9_]{50,}`）、主流 AI/支付真实前缀密钥（`sk-(?:proj|ant|live)-[A-Za-z0-9_-]{20,}`）、Slack Token（`xox[baprs]-[A-Za-z0-9-]{20,}`），发现即 `add_issue` 并 `exit 1`，确保正常示例占位符（如 `<YOUR_API_KEY>`）0 误报。
5. 同步更新 `templates/core/agents/verification.md` §2 门禁判定表；将 `lib/kit_helper.py` 中的栈探测与草案渲染拆分为职责单一的 `lib/stack_detector.py`（守住单文件 ≤ 400 行硬阈值），增强 `--detect-stack` 识别认证组件（JWT/NextAuth/Passport/PyJWT/Spring Security 等）与 AI SDK（OpenAI/Anthropic/LangChain/AI SDK/MCP 等）并在 `constraints.md` 草案自动关联 `docs/rules/15`。

### 4.6 `LLM-PROMPT.md` 一句话 Prompt 自驱 Runbook 与项目级 `README.md` 同步

![一句话 Prompt 集成与升级使用时序图](./diagrams/usage-sequence.png)

- **顶部可直接复制的一句话 Prompt**（同时置于 `README.md` 顶部与 `LLM-PROMPT.md` 顶部，开箱即用）：
  - **新旧项目集成 / 升级（本地路径）**：
    > `按 <AgentKit本地路径>/LLM-PROMPT.md 为当前项目自动集成或升级 AgentKit 骨架（自动识别新项目/存量代码库/旧骨架，涉及迁移或接管先向我确认，完成后跑通门禁）。`
  - **新旧项目集成 / 升级（远端 Git URL）**：
    > `从 <AgentKit Git URL> 临时获取并按其中 LLM-PROMPT.md 为当前项目自动集成或升级 AgentKit 骨架（自动识别新项目/存量代码库/旧骨架，涉及迁移或接管先向我确认，完成后跑通门禁并清理临时目录）。`
  - **日常多模型迭代开工（接入骨架后的项目内使用）**：
    > `按 .agents/workflow.md 与 .agents/collaboration.md 开始新迭代：先以 Planner 角色评估复杂度（S/M/L）并只读最小上下文产出 spec.md（M/L 级附 ./diagrams/*.png 业务流程图），停在确认门 ⑤ 等我拍板后再写 plan.md。`
- **项目级 `README.md` 与稳定图表资产同步**：
  - 将最新 4 张高清 PNG 同步到项目级稳定目录 `docs/assets/{architecture,usage-sequence,workflow,sequence}.png` 并直接嵌入根 `README.md`（与不可变的历史迭代快照 `docs/features/FEAT-NNN/diagrams/` 解耦）；
  - 在 `templates/core/agents/workflow.md` §6（归档与完成）与 `templates/core/docs/templates/checklist-template.md` 固化通用规范：**迭代更新架构图、时序图或对外用法时，归档前同步项目级 `README.md` 及其稳定路径图表**。
- **正文确定性 Runbook**：指导 AI 助手按 A（新项目）/ B（存量代码仓）/ C（旧版 AgentKit）/ D（第三方 `.agents/`）四分支自动决策，高风险迁移/接管前必停手请用户确认，完成后强制执行 `bash scripts/verify-agent.sh` 并汇报退出码、待复核 Overlay 清单与建议的 `chore(agent-kit)` 提交命令；彻底清除旧 `show/agent-kit` 与 `01–11` 残留。

---

## 5. 架构与文件改动清单

| 层 | 文件 | 改动类型 | 职责说明 |
|----|------|----------|----------|
| adapters | `templates/adapters/{AGENTS,CLAUDE,grok-rules,trae-rules}.md` | 修改 | 补「分阶段/多角色仅按 `collaboration.md §2` 加载最小集」路由句 + 补齐 OpenCode 工具列表 |
| core | `templates/core/agents/{README,skills/README,rules,workflow,collaboration,verification}.md` | 修改 | 补 OpenCode 映射、扩 `rules.md` 至 `00–14`、完善务实多模型协作与短口令、`verification.md §1.1` 保护区与 §2 门禁表 |
| core | `templates/core/docs/rules/{01,03,04,05,07,08,09,10,11}-*.md` | 修改 | 深化 `03`/`07`；升级 `11`（文档接力+五工具 Subagent 速查样例）；微调其余细则补非 Web 豁免、存量纳管与 `chore(agent-kit)` 豁免 |
| core | `templates/core/docs/rules/{12-frontend-engineering,13-middleware-and-integration,14-api-and-security,15-system-security}.md` | 新增 | 全栈四份新细则（前端工程与打包/RSC 安全、中间件与外部集成、API 契约与基础边界、**全栈系统安全与纵深防御**） |
| core | `templates/core/docs/templates/{spec,plan,checklist,test-report,handoff}-template.md` | 修改 | 全栈级四文档模板升级（含 `./diagrams/*.png` 引导、禁改清单、**安全威胁与信任边界核对**、全栈核对与越权负向测试、分层测试矩阵、handoff ≤ 80 行） |
| core | `templates/core/scripts/verify-agent.sh` | 修改 | 扩至 `00–15`（16 份）、对齐 6 模板占位、补 `review-report/*.md` 与 `handoff ≤ 80 行` 校验、新增 `./diagrams/*.png` 断链及**高置信度明文私钥/凭证防泄漏扫描** |
| core | `templates/core/scripts/render-diagram.sh` | 新增 | 零依赖 PNG 图表渲染脚本（Chrome headless 2x / `mmdc` / `dot` 自动探测 + 标准 `file://` URI 编码） |
| overlay | `templates/overlay/agents/{constraints,architecture,design}.md` | 修改 | 精简偏 Web 默认占位，适配自动探测、场景预设与 `docs/rules/15` 引用 |
| overlay | `templates/overlay/profiles/{web-fullstack,backend-api,frontend,cli-lib,monorepo}/` | 新增 | 新项目五类场景化 overlay 预设（分层模板 + `docs/rules/15` 适用/豁免 + 零 UI / 无库 / 无中间件豁免） |
| optional | `templates/optional/skills/code-review/{SKILL.md,references/review-report-template.md}` | 修改 | 增「审查角色与模型」审计栏、系统安全纵深检查点（Mass Assignment/多租户/TOCTOU/SSRF/RSC/LLM Tool）及不适用视角豁免 |
| installer | `install-agent-kit.sh`、`lib/kit_helper.py`、`lib/stack_detector.py` | 修改/新增 | 新增 `--upgrade`、`--dry-run`、`--migrate-dot-agent`、`--adopt-agents`、`--detect-stack`（含认证与 AI SDK 安全域识别）、`--profile`、缺省 `name/slug` 自动推断、`verification.md §1.1` 自动回填（栈探测独立拆为 `lib/stack_detector.py`，严格守住单文件 ≤ 400 行、单函数 ≤ 50 行阈值） |
| docs | `README.md`、`docs/assets/*.png`、`LLM-PROMPT.md`、`CHANGELOG.md`、`VERSION` | 新增/修改 | 重渲并同步最新 `00–15` 架构图至 `docs/assets/architecture.png` 与本迭代 `./diagrams/architecture.png` 并嵌入根 `README.md`；顶部提供「一句话用法 Prompt」与全场景速查；重构 `LLM-PROMPT.md` 四分支 Runbook；更新 `1.3.0` 变更记录 |
| 本仓治理 | 本仓 `.agents/`、`docs/rules/`、`docs/templates/`、`scripts/`、`AGENTS.md` 等 | 同步 | 用新版 `install-agent-kit.sh --upgrade` 自升级验证本仓自身 |
| **禁改** | 已存在的 `fix/verify-agent-unbound-var` 热修分支、目标仓既有业务 overlay 与第三方 `.agents/` 非受控子目录 | 禁改 | 保持热修分支独立干净；安装器对已有业务配置与第三方资产零静默覆盖 |

---

## 6. 分步实施顺序

1. **最终确认门**：获用户确认本收敛版 `spec.md` 与 `plan.md` 后进入编码。
2. **Step 1（Core 规约、全栈细则 `00–14` 与四文档模板）**：更新 4 份适配器指针、`.agents/*` 执行口、细则 `01–14`（含新增 `12/13/14` 与深化 `03/07`）、五份文档模板及 `code-review` skill。
3. **Step 2（Overlay 场景预设与脚本升级）**：新增 `templates/overlay/profiles/*`、`templates/core/scripts/render-diagram.sh`，升级 `templates/core/scripts/verify-agent.sh`。
4. **Step 3（安装与一键升级引擎）**：升级 `install-agent-kit.sh` 实现 `--upgrade`、`--dry-run`、`--migrate-dot-agent`、`--adopt-agents`、`--detect-stack`、`--profile`、缺省 `name/slug` 推断与 `verification.md §1.1` 自动保活。
5. **Step 4（`LLM-PROMPT.md` / `README.md` / `CHANGELOG.md` 与本仓自升级）**：重写一句话 Prompt 自驱入口，并用新版脚本自升级 AgentKit 本仓验证。
6. **Step 5（9 组端到端回归测试 + 交叉审查 + 验收报告）**：在独立临时目录跑完 §8 全部 9 组正反例回归测试，更新 `checklist.md` 与 `test-report.md` 真实输出摘要，呈交用户确认门 ⑭。

---

## 7. 风险与回滚

| 风险 | 缓解措施 | 回滚方案 |
|------|----------|----------|
| 老项目已有第三方/自建 `.agents/` 被误覆盖 | 严格检测 `<!-- agent-kit-core: ... -->` 头标记；第三方子目录只读不动；无标记同名文件默认拒覆，`--adopt-agents` 必先整份备份至 `.agents/.backup-<ts>/` | 从 `.agents/.backup-<ts>/` 一键还原 |
| `verification.md §1.1` 老格式提取异常 | 提取失败时自动备份旧文件为 `.agents/verification.md.bak.<ts>` 并打印警告，绝不静默丢数据 | 从备份文件还原 |
| `.agent/` 迁移误删老文件 | 仅复制 overlay + 将旧目录重命名为 `.agent.bak.<ts>`，不执行 `rm -rf` | 将 `.agent.bak.<ts>` 改回 `.agent/` |
| 目标机无 Chrome 且无 `mmdc`/`dot` | `render-diagram.sh` 报错并打印明确安装提示，不产空文件；S 级微改动可豁免图表 | 任选本地绘图工具导出 PNG 至 `./diagrams/` |
| 存量代码库技术栈非常规导致误判 | 探测脚本严格只读、区分「已识别项」与「待确认项」、绝不覆盖人工 overlay | 手工修正 overlay 草案 |

---

## 8. 验证计划（实施后必跑，共 9 组自动化回归场景）

在独立临时目录构造以下 9 组端到端验证，全部输出真实命令与退出码并写入 `test-report.md`：

1. **空仓最小安装 + 缺省 `name/slug` 自动推断**：不传 `--name`/`--slug` 初始化空仓，验证 `00–14`（15 份细则）、`render-diagram.sh` 就绪且 `verify-agent.sh` 退出码 `0`。
2. **`1.1.0` 老仓（`.agent/`）一键升级与迁移验证**：先不带 `--migrate-dot-agent` 验证精准拒绝；带 `--upgrade --migrate-dot-agent` 验证自动反推项目信息、旧 overlay 无损迁入 `.agents/`、旧目录备份保留、门禁 `0`。
3. **`1.2.0` 老仓（旧版 AgentKit `.agents/` + 自定义 `verification.md §1.1`）一键升级验证**：先 `--upgrade --dry-run` 验证零磁盘写入；再 `--upgrade` 验证自定义 §1.1 命令与业务 overlay 原样保留且门禁 `0`。
4. **第三方/自建 `.agents/` 老仓无损适配验证**：构造含 `.agents/rules/custom.md`、`.agents/workflows/deploy.md`、`.agents/skills/my-skill/SKILL.md` 与无标记 `.agents/README.md` 的仓库；验证不加 `--adopt-agents` 默认拒覆；加 `--adopt-agents` 后备份至 `.agents/.backup-<ts>/`、第三方目录完整保留且门禁 `0`。
5. **存量业务代码仓自动探测接入验证**：构造模拟 Node/TS 全栈仓（React + Prisma + Redis + `package.json` scripts）与 Python FastAPI 仓，跑 `--detect-stack` 接入，验证识别准确、生成 overlay 草案与真实 §1.1 命令、且重跑不覆盖已有人工 overlay，门禁 `0`。
6. **新起项目 5 类场景预设初始化验证**：分别用 `--profile web-fullstack`、`backend-api`、`frontend`、`cli-lib`、`monorepo` 初始化，验证分层与豁免项准确贴合场景且门禁 `0`。
7. **门禁负例验证（含 `review-report/` 占位与 `./diagrams/*.png` 断链）**：分别构造指针红线拷贝、未登记索引、`review-report/R01-2026-12-19.md` 占位、`plan.md` 引用缺失/空 `./diagrams/missing.png`，验证全部精准报错 `exit 1`；补齐有效 PNG 后退出码 `0`。
8. **`render-diagram.sh` PNG 渲染实测**：渲染样例 HTML 至 `./diagrams/smoke.png`，验证输出为非空有效 PNG（`file` 确认）并通过 `verify-agent.sh`。
9. **本仓自升级、`README.md` 图表与 `LLM-PROMPT.md` 洁净度检查**：用新版 `install-agent-kit.sh --upgrade` 升级 AgentKit 本仓（确认本仓 overlay 与 §1.1 完整保留），校验 `README.md` 顶部含一句话用法 Prompt 且内嵌的 `docs/assets/*.png` 全部存在非空，检查 `LLM-PROMPT.md` / `README.md` 无 `show/agent-kit` 或旧 `01–11` 残留，全脚本 `bash -n` 与本仓 `verify-agent.sh` 退出码 `0`。
10. **全栈系统安全五层闭环回归验证（对应 F-14 / AC-12 / E-17~E-20）**：① 验证 `00–15`（16 份细则）在初始化与老仓 `--upgrade` 后一次通过门禁且 4 份入口指针仍 ≤ 1 屏；② 在含 JWT/NextAuth 与 OpenAI/Anthropic SDK 的模拟存量仓运行 `--detect-stack`，验证 `constraints.md` 草案自动识别认证与 AI 组件并关联 `docs/rules/15-system-security.md`；③ 在治理/迭代文档中分别注入模拟 PEM 私钥头、`AKIA...`、`ghp_...`、`sk-proj-...` 验证 `verify-agent.sh` 精准报错 `exit 1`，替换为合规占位符 `<YOUR_API_KEY>` 后恢复退出码 `0`；④ 重渲 `architecture.png` 同步 `00–15` 并视觉复核无裁切。

---

## 确认记录

| 日期 | 确认人 | 结论 | 备注 |
|------|--------|------|------|
| 2026-12-19 | 用户 | ✅ 确认通过 | 确认收敛版 plan，按 §6 启动实施 |
| 2026-12-19 | 用户 | ✅ 确认通过 | 确认补充全栈系统安全纵深规约 `15-system-security.md` 与五层安全闭环 Plan（方案 A），放行开工落地 |
