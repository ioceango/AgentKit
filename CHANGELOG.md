# Changelog

## 1.3.0

- **务实多模型协作与 Token 控本**（面向 OpenCode / Antigravity / Codex / Claude Code / Trae 等跨工具场景，零脆弱配置生成器）：
  - 新增 `.agents/collaboration.md` 执行口：S/M/L 复杂度分档（S 级微改动支持 `spec+plan+checklist` 合并 1 次编码前确认快通道）、四角色（Planner / Implementer / Reviewer / Verifier）能力档位与最小上下文、4 句跨工具复制即用启动短口令、连败 ≥ 2 次动态升级熔断、≤ 80 行 `handoff` 交接协议、单编号独占并发互斥、Antigravity Artifacts 防双源落地映射与模型冲突交用户裁决。
  - 新增 `docs/rules/11-multi-model-collaboration.md` 细则（含五大工具单工具内 Subagent 进阶配置速查样例）与 `docs/templates/handoff-template.md`。
  - 修正 4 份工具入口纯路标（`AGENTS.md`、`CLAUDE.md`、`.grok/rules`、`.trae/rules`），补齐 **OpenCode** 映射并新增「分阶段/多角色仅按 `collaboration.md §2` 加载最小集」路由句，消除多会话启动全读 8 份规约的 Token 浪费。
- **全栈基础工程与纵深系统安全规范体系升级（`docs/rules/00–15` + `docs/rules/custom/` 三级用户扩展槽）**：
  - 新增 `12-frontend-engineering.md`（组件/状态分层、唯一请求端、SSR 一致性、性能/CWV、XSS/伪协议、`NEXT_PUBLIC_` 与 RSC 防泄密）、`13-middleware-and-integration.md`（Redis TTL+抖动、MQ 幂等/DLQ/Outbox、分布式定时任务与锁、Webhook 验签、上传魔数校验）、`14-api-and-security.md`（API 契约、UTC 时间与整数/Decimal 金额精度、流式防 OOM、接口级 OWASP 基线）、**`15-system-security.md`**（认证令牌轮换吊销、DTO 防批量赋值、多租户跨 DB/缓存/MQ/向量库全链路隔离、原子条件扣减防 TOCTOU、CSPRNG/AEAD/常量时间验签、Dialer 层防 DNS Rebinding SSRF、LLM Prompt Injection/Tool 服务端强注身份/RAG ACL/配额熔断、不可篡改审计与 CI 防注入）。
  - 深化 `02`（结构化 JSON / Metrics·Traces / 防日志风暴）、`03`（SOLID、并发幂等、AI 禁弱化测试断言与臆造 API）、`06`（测试隔离防 Flaky、越权拒绝/恶意入参负向安全测试断言、契约与迁移回滚）、`07`（连接池、防 N+1、分页、在线 DDL、软删唯一键、读写分离）、`09`（多环境隔离、Liveness/Readiness 探针、灰度与备份演练）；高敏安全改动显式禁止走 S 级快通道；微调 `00/01/04/05/08/10`。
  - 新增官方项目扩展槽 **`docs/rules/custom/`**（`docs/rules/custom/README.md` 属 Overlay，升级永不覆盖），明确三级扩展体系与覆盖优先级（`constraints.md` > `docs/rules/custom/*` > `01–15`），并由 `verify-agent.sh` 条件校验非空、无占位与索引登记。
- **Spec / Plan 可视化 PNG 图表化、全栈四文档模板与门禁增强**：
  - 升级 `spec/plan/checklist/test-report` 四模板与 `code-review` skill：M/L 级迭代要求在 `./diagrams/` 产出高清 PNG（架构图、时序图、流程图，S 级可豁免）；补齐禁改清单、**安全威胁与信任边界核对**、全栈专项核对与越权负向测试、分层自动化测试矩阵、审查模型审计栏与项目级 `README.md` / 稳定图表同步规范。
  - 新增零依赖 `scripts/render-diagram.sh`（自动探测本机 Chrome/Chromium headless 2x、`mmdc`、`dot` 渲染 PNG，标准 `file://` URI 编码兼容特殊字符路径并校验 PNG 魔数）。
  - 升级 `scripts/verify-agent.sh`：必检扩至 `00–15`（16 份）；对齐全套 6 份官方模板真实占位符与 `.agents/`·指针中的 `{{...}}` 变量残留检查；新增治理与迭代文档高置信度明文私钥/高危凭证（PEM 私钥、`AKIA*`、`ghp_*`、`github_pat_*`、`sk-proj-*/sk-ant-*` 等）防泄漏扫描；修复漏检 `review-report/*.md` 子目录占位标记、空文件与 `handoff` 超 80 行校验，以及 4 处变量名紧跟中文全角标点在 `set -u` 下触发 `unbound variable` 的崩溃；新增 1.3.0 M/L 级文档缺图校验、`spec.md`/`plan.md` 的 `./diagrams/*.png` 与 `test-report.md` 表格/链接 `./test-report/S*.png` 防断链与空文件拦截（零 UI 行内代码举例免误报）；去除 MCP 模板中 macOS 专有浏览器路径硬编码以适配跨平台。
- **新旧项目一键适配、存量自动探测与一句话 Prompt**：
  - `install-agent-kit.sh`（配套零依赖 `lib/{kit_helper,stack_detector}.py`）新增 `--upgrade`、`--dry-run`、`--migrate-dot-agent`（`.agent/` 备份迁移，隐含核心/指针刷新并自动修正含 MCP 的 `.grok/config.toml` 旧路径）、`--adopt-agents`（已有手写指针或第三方无标记 `.agents/` 先备份至 `.agents/.backup-<ts>/` 再接管，第三方子目录只读不动）、`--detect-stack`（基于 Overlay 缺失自动对场景 B/D 存量业务仓执行技术栈/DB/中间件/UI/**鉴权与 AI SDK**/测试命令只读探测与草案生成）、`--profile`（5 类新项目场景预设）、缺省 `name/slug` 自动推断与 `verification.md §1.1` 保护区自动保活。
  - 重构 `LLM-PROMPT.md` 与根 `README.md`：顶部提供可直接复制的「一句话用法 Prompt」与四分支自驱 Runbook，同步嵌入 `docs/assets/{architecture,usage-sequence,workflow,sequence}.png` 高清图表。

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
