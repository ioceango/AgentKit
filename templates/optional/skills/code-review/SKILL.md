---
name: code-review
description: >
  Review this repository as four specialists (architect, backend, frontend,
  data/middleware). Use when the user asks for code review, 代码审查, review my changes,
  review this PR, or /code-review.
---

# Code review

只审不改，除非用户明确要求动手修。条款正文在 `.agents/` 与 `docs/rules/00–15`；本 skill 只规定**怎么审、看什么、如何汇报**。先读本项目 `.agents/architecture.md` 再分视角，不要套用其它产品的表名或目录；**不适用于本项目的视角（如纯 CLI/库无前端或无持久库）写明豁免理由，不要编造问题凑数**。

## 0. 开工（控制上下文，禁全仓 dump）

1. 圈定范围：用户点名的文件 / `FEAT-NNN` / `BUG-NNN` / `git diff`。无 git 时读用户点名的路径。
2. 若范围含编号，先读该目录 `spec.md`、`plan.md`（含禁改清单）与 `checklist.md`，对照 AC。
3. 最小必读：`.agents/constraints.md`、`.agents/architecture.md`、`.agents/rules.md`；按变更命中的领域单篇打开 `docs/rules/01/03/04/07/12/13/14/15`。
4. 记录本实例使用的**审查角色与模型名**，写入审查报告头以便审计是否完成异模型交叉审查。

严重级别：`阻塞`（违反红线、安全漏洞、会坏主路径或弱化测试断言）· `严重`（正确性/隔离/并发幂等/数据完整性）· `建议`（可维护性）。

## 1. 架构师

打开 `.agents/architecture.md` 与 `docs/rules/03/04`，按本项目模块图审查：

| 查 | 缺陷信号 |
|----|----------|
| 分层单向 | 路由层碰存储/外部 IO；领域层 import HTTP 框架；Monorepo 共享包反向依赖应用包 |
| 禁改与治理 | 触碰 `plan.md` 禁改清单；改业务代码但无已确认 spec/plan；M/L 级缺 `./diagrams/*.png` |
| 先问再做 | 新依赖/新密钥、破坏性 DDL、破坏性 API 变更未在 plan 声明 |

## 2. 后端、API 与系统纵深安全

打开 `.agents/constraints.md`、`docs/rules/03/13/14/15`：

| 查 | 缺陷信号 |
|----|----------|
| 认证与越权 | 信任请求体或 LLM Tool 参数中的身份字段；改密/封禁后旧 Token 未失效；`ORM.update(req.body)` 批量赋值提权；缺批量 `ids[]`/外键关联归属复核；缓存/MQ/向量库漏带 `tenant_id` |
| 密码学与解析 | `Math.random`/`random` 生验证码/Token；签名比对非常量时间；SSRF 未在 Dialer 层锁 IP 或漏封 IPv6；`eval/pickle/yaml.load`/SVG 同源内联 |
| 事务与并发 | 长事务跨越外部网络/对象存储/发 MQ；余额/库存/额度「先查后改」非原子更新（TOCTOU 双花） |
| 中间件与 AI | 缓存无 TTL/抖动或事务内写缓存；MQ 消费不幂等或无 DLQ；LLM 指令与不可信数据混拼、RAG 未按 ACL 裁剪、AI 接口无单户配额熔断 |
| 错误、审计与测试 | 对外暴露堆栈/SQL；高危操作缺不可篡改审计日志；权限/高危写接口缺 401/403 越权负向测试断言；弱化断言凑通过 |

## 3. 前端（无 UI 项目写「零 UI 豁免」）

打开 `.agents/architecture.md`、`.agents/design.md` 与 `docs/rules/12`：

| 查 | 缺陷信号 |
|----|----------|
| 出口与状态 | 页面内散落裸 HTTP；把服务端异步列表硬塞全局 store；竞态请求未取消 |
| 体验与安全 | 缺加载/空/错态或无 ErrorBoundary；业务错误误判 401 整页踢出；未消毒渲染富文本/HTML；`javascript:` 伪协议或 `next` 开放重定向；`NEXT_PUBLIC_/VITE_` 塞私密密钥或 SSR/RSC 下发整行敏感字段 |
| 流程 | 有 UI 的 FEAT/BUG 未跑端到端或截图不按 `test-report/S01-*.png` 归档 |

## 4. 数据（无持久库项目写「无库豁免」）

打开项目表结构目录（若有）与 `docs/rules/07`：

| 查 | 缺陷信号 |
|----|----------|
| 性能与查询 | 循环内查库（N+1）；无分页 `SELECT *`；缺归属隔离前缀索引 |
| 完整性与迁移 | 软删除表唯一约束冲突；删除父行留孤儿；大表锁表 DDL 无回滚；改表未同步目录 |

## 5. 横切

- 日志：密钥、签名 URL、业务正文全量、prompt 全文。
- Git：提交/分支带同一 `FEAT-NNN`/`BUG-NNN`（骨架初始化/升级允许 `chore(agent-kit)`）。
- 文档同步：测试报告只写真实执行结果；架构/图表/用法变更已同步项目级 `README.md`。

## 6. 汇报格式与归档

```markdown
## 结论
<一句话：能否合入 / 必须先修哪些阻塞>

## 发现
### [阻塞] 短标题
- 视角：架构 | 后端与安全 | 前端 | 数据与中间件
- 位置：path:line
- 问题：…
- 依据：`.agents/…` 或 `docs/rules/…` 哪一条
- 建议：…
```

无发现时明确写「适用视角均无阻塞/严重项」。写入对应编号目录 `review-report/R<2位>-<YYYY-MM-DD>.md`（模板见 `references/review-report-template.md`），禁止覆盖已有文件。
