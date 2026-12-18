<!-- agent-kit-core: {{KIT_VERSION}} -->
# Plan：<一句话标题>

> 复制本模板到对应编号目录的 `plan.md`。前置条件：同目录 `spec.md` **已获用户确认**。

## 基本信息

| 项 | 内容 |
|----|------|
| 迭代号 | `FEAT-NNN-slug` 或 `BUG-NNN-slug` |
| 关联分支 | `feat/FEAT-NNN-slug` 或 `fix/BUG-NNN-slug` |
| 对应 Spec | `./spec.md` |
| 复杂度分档 | S / M / L |
| 预估工作量 | |
| 确认状态 | ⬜ 未确认 / ✅ 已确认（确认人 + 日期） |

## 1. 方案概述与取舍

<3–6 句话说明整体技术思路与关键取舍。>

### 备选方案对比

| 方案 | 优点 | 缺点 | 是否采用 |
|------|------|------|----------|
| A： | | | ✅ / ❌ |
| B： | | | ✅ / ❌ |

## 2. 架构图、时序图与执行流程图（PNG）

> **M / L 级迭代强制**：使用 `bash scripts/render-diagram.sh` 渲染高清 PNG 至 `./diagrams/`（如 `./diagrams/architecture.png`、`./diagrams/sequence.png`、`./diagrams/workflow.png`），视觉复核无裁切/重叠后内嵌于此；**禁止仅用粗糙 ASCII 线框图替代关键架构与时序**。S 级微改动可写明「S 级微改动豁免图表」。

<在此内嵌系统架构图、核心调用时序图、数据/执行流程图 PNG，或写明 S 级豁免>

## 3. 架构分层与改动 / 禁改文件清单

按 `.agents/architecture.md` 列出将新增、修改与**明确禁改**的文件边界。

| 层 | 文件 / 目录 | 改动类型 | 职责说明 |
|----|-------------|----------|----------|
| | | 新增 / 修改 | |
| **禁改** | <明确不得触碰的目录、历史迁移或模块> | **禁改** | <说明保护原因> |

## 4. 数据、中间件与 API 契约变更（不适用项注明「无」）

- **数据库变更**（参考 `docs/rules/07-database.md`）：表/字段/索引/迁移与大表锁表评估、回滚脚本、表结构目录同步。
- **中间件与外部集成**（参考 `docs/rules/13-middleware-and-integration.md`）：缓存 Key/TTL 策略、MQ 幂等键/DLQ/Outbox、外部超时与降级。
- **API 契约与接口边界**（参考 `docs/rules/14-api-and-security.md`）：接口入参/出参、时间/金额精度、错误码、`Idempotency-Key` 与向后兼容策略。
- **全栈系统安全与信任边界**（参考 `docs/rules/15-system-security.md`，无新增攻击面注明「无新增信任边界」）：① 服务端身份/多租户全链路隔离（DB/缓存/MQ/向量库）；② 入参 DTO 白名单（禁 Mass Assignment）与外部 URL/上传沙箱；③ 会话令牌轮换吊销、CSPRNG/常量时间验签与资金/库存原子扣减防并发双花；④ LLM Tool 服务端强注身份与高危操作审计日志。
- **前端工程落点**（参考 `docs/rules/12-frontend-engineering.md`）：页面/组件拆分、状态分层、唯一请求出口、空/错/加载态、`NEXT_PUBLIC_/VITE_` 与 SSR/RSC 防敏感字段泄漏。

## 5. 分步实施顺序与可选多模型分工

> 单模型按序推进；M/L 级多模型协作可参考 `.agents/collaboration.md`（高推理 Planner → 轻量 Implementer → 严谨/异模型 Reviewer → Verifier）。

1. <Step 1>
2. <Step 2>
3. <Step 3>
4. 文档与项目级 `README.md` / 稳定图表同步（若架构或对外用法有变化）

## 6. 风险与回滚

| 风险 | 缓解措施 | 回滚方案 |
|------|----------|----------|
| | | |

## 7. 验证计划

按 `.agents/verification.md` 列出将执行的分层命令（⓿ 门禁 → ① 静态 → ② 单测 → ③ 集成/中间件 → ④ 构建 → ⑤ E2E 与 `test-report/S01-*.png` 或零 UI 豁免）。

---

## 确认记录

| 日期 | 确认人 | 结论 | 备注 |
|------|--------|------|------|
| | | 确认 / 需修改 | |

> **未获确认前不得开始编码。**
