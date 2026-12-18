# Checklist：全栈工程规范升级、务实多模型协作、PNG 图表化与新旧项目一键适配

> 条目由 `plan.md` 任务项 + `spec.md` 验收标准**一一对应**生成，不允许合并。

| 项 | 内容 |
|----|------|
| 迭代号 | `FEAT-001-multi-model-collaboration` |
| 关联分支 | `feat/FEAT-001-multi-model-collaboration` |
| 关联文档 | `./spec.md`、`./plan.md`、`./test-report.md`、`./review-report/R01-2026-12-19.md`、`./review-report/R02-2026-12-19.md`、`./review-report/R03-2026-12-19.md` |
| 最后更新 | 2026-12-19 |

## 1. 功能验收（对应 spec 的 AC-01 ~ AC-12）

| 编号 | 验证项 | 状态 | 实际结果 / 证据 |
|------|--------|------|-----------------|
| AC-01 | 4 份入口指针明确“分阶段/多角色仅按最小集加载”且 ≤ 1 屏；`collaboration.md` 定义 S/M/L 分档、四角色档位/权限、连败升级、≤80 行 handoff 与 4 句短口令；细则 `11` 附五工具 Subagent 速查样例 | ✅ | 4 份指针 29–33 行；`collaboration.md` 与 `docs/rules/11` 已落地并同步至本仓 `.agents/` |
| AC-02 | 新增 `12/13/14` 并深化 `02/03/06/07/09`；落地 `docs/rules/custom/` 三级扩展槽与优先级声明；`verify-agent.sh` 覆盖 `00–14` 与 `custom/*.md` 校验且 `--upgrade` 不覆盖 `custom/` | ✅ | T10 实测 `--upgrade` 完整保留 `docs/rules/custom/`，门禁拦截未登记与占位自定义细则，15/15 通用细则通过 |
| AC-03 | `spec/plan` 模板明确 M/L 级迭代产出 `./diagrams/*.png`（S 级可豁免）；`scripts/render-diagram.sh` 实测生成有效 PNG；`verify-agent.sh` 拦截断链/空 PNG 返回 `exit 1` | ✅ | T7+T8 实测通过：`render-diagram.sh` 产出 22332B 有效 PNG，断链/空图精准 `exit 1` |
| AC-04 | `spec/plan/checklist/test-report/handoff` 五模板与 `code-review` skill 完成全栈级升级；`verify-agent.sh` 拦截 `review-report/R*.md` 子目录占位 | ✅ | 5 模板与 `code-review` 已升级；T7 实测拦截 `review-report/R01-2026-12-19.md` 占位 |
| AC-05 | 模拟 `1.1.0`（`.agent/`）、`1.2.0`（旧 `.agents/` + 自定义 §1.1）与第三方 `.agents/` 三类仓库一键升级：来源识别准确、非受控目录与备份完整保留、业务 overlay 与 §1.1 零丢失且过门禁 | ✅ | T2+T3+T4 全部通过：`--dry-run` 零写入、`.agent.bak.*`/`.backup-*` 备份完整、第三方子目录无损 |
| AC-06 | 模拟 Node/TS 全栈仓与 Python API 仓运行 `--detect-stack` 接入：准确识别技术栈/DB/中间件/UI/测试命令、生成 overlay 草案且不覆盖已有人工 overlay，过门禁 | ✅ | T5 实测 React/Express/Prisma/Redis/FastAPI/pytest 与命令识别准确，重跑不覆盖人工 overlay |
| AC-07 | 空仓按 5 类 `--profile` 预设初始化：生成的 overlay 分层与不适用豁免贴合场景且一次过门禁 | ✅ | T6 实测 5 类预设全部写入对应豁免/分层并通过 `verify-agent.sh` |
| AC-08 | `LLM-PROMPT.md` 与 `README.md` 顶部提供「一句话 Prompt」与四分支 Runbook（无 `show/agent-kit` / 旧 `01–11` 残留）；安装器支持缺省 `name/slug` 自动推断 | ✅ | T1+T2+T9 实测缺省推断准确，grep 零陈旧残留 |
| AC-09 | 用新版 `install-agent-kit.sh --upgrade` 自升级本仓，本仓 overlay 与 §1.1 完整保留，`bash -n` 与 `verify-agent.sh` 退出码 `0` | ✅ | 本仓 `--upgrade` 实测 `preserved §1.1` + 6 个 overlay `skip` + 门禁退出码 `0` |
| AC-10 | 根 `README.md` 顶部提供可直接复制的一句话用法 Prompt、同步最新用法并内嵌 `docs/assets/{architecture,usage-sequence,workflow,sequence}.png` 无断链；`workflow.md` §6 与 `checklist-template.md` 固化 README/图表同步条款 | ✅ | T9 实测 4 张稳定图表均存在非空且已内嵌 `README.md`；`workflow.md` §6 与模板已固化 |
| AC-11 | 异模型审计 6 项缺陷闭环与 S 级确认快通道：安装器 `--adopt-agents`/`--migrate-dot-agent` 状态机与场景 D 栈探测修复、门禁对齐 6 份模板真实占位符与空文件/`handoff` 行数/`{{...}}`/M·L 缺图/行内举例免误报、`render-diagram.sh` `#` 路径 URI 编码、S 级合并确认快通道及 `.agents/architecture.md`/`.gitignore`/`.mcp.json` 校准 | ✅ | T11–T18 全场景对抗回归实测通过；本仓 `--upgrade` 与 `verify-agent.sh` 退出码 `0`；归档 `R02-2026-12-19.md` |
| AC-12 | 全栈系统安全纵深规约 `15-system-security.md` 与五层安全闭环：细则扩至 `00–15`（16 份）+ `12/06` 补强 + 指针 ≤1 屏；高敏改动禁走 S 级快通道；`plan/checklist/test-report/code-review` 补信任边界核对与越权负向测试；`--detect-stack` 识别认证与 AI SDK 并关联 `15`，5 套 `--profile` 同步；`verify-agent.sh` 拦截高置信度明文私钥/凭证且占位符 0 误报；`architecture.png` 同步更新至 `00–15` | ✅ | T19–T22 全绿通过：16/16 细则就绪、指针 29–33 行、认证/AI SDK 自动关联 `15`、4 类明文密钥全拦截且占位符 0 误报、`architecture.png` 已重渲复核并归档 `R03-2026-12-19.md` |

## 2. 异常与边界场景验证（对应 spec 的 E-01 ~ E-20）

| 编号 | 场景 | 期望行为 | 状态 | 实际结果 |
|------|------|----------|------|----------|
| E-01 | 旧 `.agent/` 无 `.agents/` 直接安装/升级 | 拒绝建双目录，提示 `--migrate-dot-agent` | ✅ | T2 实测退出码 1 且未创建 `.agents/` |
| E-02 | 老仓含第三方/自建 `.agents/`（无标记同名文件 + 自定义子目录） | 第三方子目录只读不动；无标记同名文件拒静默覆盖，传 `--adopt-agents` 先备份后接管 | ✅ | T4 实测拒覆 + `--adopt-agents` 备份接管 + 第三方目录完整保留 |
| E-03 | 自定义 `verification.md §1.1` 后 `--upgrade` / `--force-core` | 自动提取保护区（兼容 1.0–1.3 老文件）并回填，0 丢失 | ✅ | T2、T3 与本仓自升级均实测保留自定义命令 |
| E-04 | 存量混合栈 / Monorepo 边界不明确 | 如实标注「已识别项 / 待确认项」，不臆造目录或命令 | ✅ | `lib/kit_helper.py` 草案显式标注「待人工确认」且不臆造目录 |
| E-05 | 存量代码库首次接入有大量历史提交 | 存量豁免 + 增量纳管，不倒推旧 FEAT | ✅ | 已写入 `05-iteration.md`、`LLM-PROMPT.md` 与探测草案 |
| E-06 | 已有完整人工 overlay 执行升级或探测 | 绝不覆盖已有人工 overlay，仅给建议 | ✅ | T3、T5 与本仓自升级均实测 `overlay skip` |
| E-07 | `review-report/R01-*.md` 子目录审查报告含占位 | `verify-agent.sh` 精准报错 `exit 1` | ✅ | T7 实测精准拦截 |
| E-08 | `spec.md` / `plan.md` 引用缺失或为空的 `./diagrams/*.png` | `verify-agent.sh` 拦截断链返回 `exit 1`；行内代码示例不误报 | ✅ | T7 实测精准拦截 `missing.png`/`empty.png`，行内反引号示例不误报 |
| E-09 | 首次装骨架/升级尚未建 `FEAT-001` 需提交 Git | `08-git.md` 显式允许 `chore(agent-kit)` 提交 | ✅ | `08-git.md`、`workflow.md` §7 与 `LLM-PROMPT.md` 已同步 |
| E-10 | 轻量模型同错连败 ≥2 次或遇架构缺口 | 规约触发停手写 handoff 升级回 Planner | ✅ | `.agents/collaboration.md` §2.2 与 `11` 已写明 |
| E-11 | 一句话 Prompt 仅给远端 Git URL 或未传 `name/slug` | 临时浅克隆执行后清理；安装器自动推断 `name/slug` | ✅ | T1/T2 实测自动推断；`LLM-PROMPT.md` Step 0 已规范远端临时浅克隆 |
| E-12 | 目标机无 Chrome 且无 `mmdc`/`dot` 调用 `render-diagram.sh` | 非零退出并给出清晰安装提示，不产空文件 | ✅ | T8 实测缺少 `mmdc` 时非零退出且未留空文件 |
| E-13 | 存量仓含手写 `AGENTS.md` 或第三方 `.agents/*`，传 `--detect-stack --adopt-agents` 或单独传 `--migrate-dot-agent`（不带 `--upgrade`），以及无 `--adopt-agents` 首装遇第三方 `.agents/README.md` | 自动覆盖冲突指针并触发探测草案；单独迁移一步通过门禁且自动更新含 MCP 的 `.grok/config.toml`；无 `--adopt-agents` 拒静默混装 | ✅ | T11/T12/T13/T14 全部实测通过，退出码与备份行为完全符合预期 |
| E-14 | 原样拷贝 6 份空白官方模板、0 字节 `review-report`/`handoff`、`>80` 行 `handoff`、残留 `{{PROJECT_NAME}}` 或 1.3.0 M/L 级缺图 | `verify-agent.sh` 全部精准 `exit 1`，代码块/行内反引号说明与 `1.0`–`1.2` 老文档 0 误报 | ✅ | T13+T15 实测 9 类负例全数精准报错 `exit 1`，`1.1` 历史 FEAT 升级 `exit 0` |
| E-15 | 零 UI `test-report.md` 正文行内反引号举例提及 `` `test-report/S01-demo.png` `` | 行内说明文字不误报断链，表格项或 Markdown 图片/链接真实断链仍精准拦截 | ✅ | T16 实测正文行内代码举例 `exit 0`，表格缺失截图 `exit 1` |
| E-16 | `render-diagram.sh` 路径含 `#`/`?`/`%`/空格/中文，或 Monorepo 子目录名含空格 | 标准 `file://` URI 编码渲染有效 PNG；探测命令对含空格子目录安全加引号 | ✅ | T17（`t8 渲染#测试目录/arch#v1.html`）生成有效 PNG，T18 生成 `(cd 'apps/my web' && ...)` |
| E-17 | 改动仅 1–2 个文件但触及登录鉴权、RBAC/多租户、资金/额度扣减、外部 URL/文件解析、密钥密码学或 LLM Tool 调用 | 规约显式禁止降级走 S 级快通道，强制按 M/L 级完成威胁边界核对、加载 `15-system-security.md` 并补越权负向测试 | ✅ | 已固化于 `workflow.md`、`collaboration.md`、`05-iteration.md` 与 `spec-template.md`（T22 实测校验通过） |
| E-18 | 治理或迭代文档中误写入明文 PEM 私钥或高危真实凭证（如 `PRIVATE KEY`、`AKIA*`、`ghp_*`、`sk-proj-*`） | `verify-agent.sh` 精准报错 `exit 1` 阻断入库；正常占位符（如 `<YOUR_API_KEY>`）0 误报 | ✅ | T21 实测 4 类凭证在 `.agents/`、指针、`custom/` 与 `test-report.md` 代码块内均精准拦截 `exit 1`，占位符 `exit 0` |
| E-19 | 纯本地 CLI / 通用库项目加载 `00–15` 全栈安全细则 | 按 `15-system-security.md` 顶部适用域自动豁免 Web 会话/Cookie/多租户/RAG 条款，保留命令/路径防注入、CSPRNG/密码学、密钥脱敏与供应链底线 | ✅ | `15-system-security.md` 顶部与 `profiles/cli-lib/constraints.md` 已对齐，T6+T22 实测通过 |
| E-20 | 存量代码仓含认证库（如 JWT / NextAuth / Passport）或 AI SDK（如 OpenAI / Anthropic / LangChain）运行 `--detect-stack` | 自动识别安全敏感依赖并在 `.agents/constraints.md` 草案提示启用 `docs/rules/15-system-security.md` | ✅ | T19（NextAuth/JOSE/OpenAI/Anthropic）与 T20（FastAPI/PyJWT/LangChain/MCP）实测准确识别并写入 `constraints.md` 与 `architecture.md` |

## 3. 规范符合性与全栈豁免

- [x] 收敛版 `spec.md` 与 `plan.md` 已获用户确认（2026-12-19）
- [x] 本迭代 PNG 图表已全部生成并视觉复核无裁切（`diagrams/{architecture,workflow,sequence,usage-sequence}.png`）
- [x] 改动严格落在 `plan.md` §5 声明的分层位置，零第三方运行时依赖
- [x] 全部脚本与辅助文件均 ≤ 400 行、函数 ≤ 50 行、`bash` 开启 `set -euo pipefail` 且中文标点前均使用 `${var}`
- [x] 无死代码；脚本与文档未写入密钥、token 或业务正文全量
- [x] 全栈豁免声明（本仓适用）：AgentKit 为纯 CLI + Markdown 治理骨架，零 Web UI / 无持久库 / 无中间件，本仓自身迭代豁免 UI 端到端截图、数据库表同步与中间件验证（以 9 组临时目录全场景回归测试替代）

## 4. 文档同步

- [x] `docs/features/README.md` 索引表已登记 `FEAT-001-multi-model-collaboration`
- [x] 已同步更新 `README.md`、`docs/assets/*.png`、`LLM-PROMPT.md`、`CHANGELOG.md`、`VERSION`（`1.3.0`）与本仓自升级 `.agents/`
- [x] 自审与异模型交叉审查报告已分别归档至 `review-report/R01-2026-12-19.md`、`review-report/R02-2026-12-19.md` 与 `review-report/R03-2026-12-19.md`（阻塞/严重项清零）
