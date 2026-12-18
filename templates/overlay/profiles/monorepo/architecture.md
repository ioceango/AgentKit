# .agents/architecture.md — 系统架构与模块职责（Monorepo 多包场景）

> 产品名：**{{PROJECT_NAME}}** · 场景预设：`monorepo`。由项目维护；套件升级不会覆盖已有内容。

## 1. 系统一块图

```
apps/（可独立部署或运行的顶层应用：web / admin / api / worker / cli）
    │ 仅允许通过 package.json / workspace 公开入口单向依赖
    ▼
packages/（共享能力包：contracts / ui / domain / sdk / utils）
    │ 禁止反向依赖 apps/*，禁止包间循环依赖
    ▼
基础设施与外部依赖（数据库 / 缓存 / MQ / 对象存储 / 第三方 API）
```

## 2. 子包职责矩阵（按本项目真实子包清单替换）

| 子包路径 | 类型 | 只做 | 禁止 |
|----------|------|------|------|
| `apps/web`（示例） | 前端应用 | 页面编排、调用共享 UI 与唯一 API 客户端 | 直连数据库、绕过导出路径读他包私有源码 |
| `apps/api`（示例） | 后端服务 | 接口、领域编排、短事务与数据访问 | 被 `packages/*` 反向 import |
| `packages/contracts`（示例） | 共享契约 | 类型定义、校验 Schema、错误码枚举 | 含运行时重依赖或业务逻辑 |
| `packages/ui`（示例） | 公共组件 | 纯展示基础组件与设计 Token | 耦合特定应用的业务请求或 store |

## 3. 数据、中间件与扩展点

- 隔离键、表结构目录与中间件落点：（按涉及子包补充）
- 扩展点：跨应用复用满 2 次再沉淀进 `packages/*`，避免过早抽象。
