# .agents/design.md — 接口与交互输出约定（纯后端服务场景）

> 产品名：**{{PROJECT_NAME}}** · 场景预设：`backend-api`。由项目维护；套件升级不会覆盖已有内容。

## 1. 零 Web UI 豁免声明

- 本项目为纯后端 API / 服务，**无 Web/GUI 前端界面**，整体豁免 `docs/rules/12-frontend-engineering.md` 与 `.agents/verification.md` §3.1 的浏览器端到端截图要求（验收以 API 契约测试、集成测试与真实命令退出码为准）。

## 2. API 输出与错误文案风格

- 响应体结构、分页字段、错误码前缀与 `retryable` 字段保持全服务统一（遵守 `docs/rules/14-api-and-security.md`）。
- 面向调用方的错误提示清晰指出「参数问题 / 权限问题 / 可否重试」，严禁暴露内部堆栈或 SQL。
