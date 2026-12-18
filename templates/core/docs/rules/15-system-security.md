<!-- agent-kit-core: {{KIT_VERSION}} -->
# 15 全栈系统安全与纵深防御规范

> **适用范围**：全栈 Web、后端服务、多租户与 AI 原生应用完整适用（接口契约与状态码基线见 `14`）。纯本地 CLI / 静态通用库可豁免 Web 会话、多租户与 RAG 条款，仍须遵守命令/路径安全、CSPRNG/密码学、反序列化防护、密钥零明文与供应链底线。

## 1. 认证会话与令牌全生命周期

- **令牌验签与状态吊销**：JWT 必须显式锁死 `alg` 白名单（严禁 `none` 与公私钥算法混淆）并校验 `iss`/`aud`/`exp`；Refresh Token 强制实施**单次轮换（Rotation）与重放检测连带吊销**；改密、登出、封禁或角色降权必须即时使服务端会话/令牌失效；登录成功必须重置会话 ID（防 Session Fixation）。
- **Cookie 与跨站防护**：基于 Cookie 的会话必设 `HttpOnly; Secure; SameSite=Lax/Strict`，一切状态变更接口必须叠加 CSRF Token 或严格 `Origin`/`Referer` 白名单校验；前端 `localStorage` 严禁存放长效 Refresh Token 或高权管理凭证。
- **OAuth2 / SSO 与验证码防爆破**：OAuth2 登录必启用随机绑定 `state` 与 `PKCE`，`redirect_uri` 必须**精确全等匹配白名单**（严禁前缀/通配符匹配防 Open Redirect 窃取授权码）；短信/邮箱验证码与重置链接必须服务端限次失败即作废、单次使用即销毁，登录与找回统一返回模糊提示（防账号枚举）。

## 2. 细粒度授权、多租户全链路隔离与防并发双花

- **严禁批量赋值（Mass Assignment）**：入参必须经显式 DTO / Allowlist Schema 白名单映射，**严禁将请求体直绑 ORM 模型或持久化实体**（防注入 `role`/`tenant_id`/`balance`/`is_admin` 提权）。
- **批量与间接对象越权复核**：批量查改删必须校验 `命中当前主体归属的记录数 == 请求去重 ID 数`（严禁部分命中即放行）；关联写入必须复核外键子资源（如 `org_id`/`address_id`/`coupon_id`）同属当前主体（防 Indirect IDOR）。
- **多租户全链路隔离**：除数据库表外，**缓存 Key、异步 MQ 消息上下文、全文检索、向量库 Namespace/Filter、对象存储路径前缀与导入导出任务**必须全链路携带并复核 `tenant_id`，严禁跨租户缓存污染或检索串数据。
- **原子扣减防并发双花（TOCTOU）**：余额、积分、库存、优惠券与配额扣减**严禁「先查后改」两步非原子操作**，必须在单条原子条件更新（如 `WHERE id = :id AND balance >= :amt` 并校验影响行数）或悲观锁/幂等状态机内完成。

## 3. 密码学、安全随机源与密钥生命周期

- **安全随机源（CSPRNG）**：会话 ID、API Token、验证码、重置凭证、盐值与 Nonce/IV **强制使用密码学安全随机源**（如 `secrets` / `crypto.randomBytes`），严禁用 `Math.random()` 或普通 `random`。
- **算法与常量时间验签**：对称加密必用 AEAD（如 `AES-256-GCM` + 每次唯一随机 Nonce，禁 `ECB` 与固定 IV）；密码仅用 Argon2id / bcrypt / scrypt；Webhook、令牌与 HMAC 签名比对**强制使用常量时间比较**（`hmac.compare_digest` / `timingSafeEqual`）防时序侧信道。
- **零明文与可轮换**：密钥仅由环境变量或 KMS 注入并预留双活轮换能力；**严禁在源码、Git 历史、`.agents/`、迭代文档、测试报告或镜像层写入明文私钥与真实凭证**。

## 4. 深层解析器、防绕过 SSRF 与文件沙箱

- **防 DNS Rebinding 与重定向 SSRF**：请求外部可控 URL 必须在**底层 Socket/Dialer 层锁定解析后的目标 IP**、禁用自动跨网段重定向（或逐跳重验 IP），同时封禁 IPv4 与 IPv6 环回/私网/链路本地/云元数据段（`127.0.0.0/8`、`10.0.0.0/8`、`172.16.0.0/12`、`192.168.0.0/16`、`169.254.0.0/16`、`::1`、`fc00::/7`、`fe80::/10`）。
- **解析器与执行禁令**：严禁对不可信输入调用 `eval`/`new Function`/`pickle`/`yaml.load`（必用 `safe_load`）、开启外部实体的 XML（防 XXE）或服务端动态模板拼装（防 SSTI）；匹配用户长输入的正则须限长或用线性引擎（防 ReDoS）。
- **文件回显沙箱**：除校验上传大小、后缀白名单与文件头魔数外，下载与回显必带 `X-Content-Type-Options: nosniff`；SVG/HTML 等高危格式严禁主站同源内联渲染（强制 `Content-Disposition: attachment` 或走无 Cookie 独立静态沙箱域名）。

## 5. AI / LLM 原生应用安全（引入 AI 能力时强制）

- **指令/数据隔离**：用户输入、网页抓取与外部文档必须作为不可信数据隔离封装，**严禁将模型输出直接拼入 SQL、Shell、文件路径、代码执行或权限判定**（防直接/间接 Prompt Injection）。
- **Tool / MCP 服务端强注身份**：工具执行的 `user_id`、`tenant_id` 与权限边界**必须由后端从已认证会话强制注入，严禁信任模型在工具参数中生成的身份字段**；删数据、调资金、发外信等高危 Tool 必经服务端策略校验与人工二次确认。
- **RAG 权限裁剪与预算熔断**：向量/知识库检索必须在召回阶段按当前主体 ACL 过滤；模型输出的 Markdown/HTML 渲染前必走白名单消毒并阻断不可信外链图片自动外带数据；AI 接口必配单户并发限流、输入长度硬顶、`max_tokens` 上限与配额熔断（防 Denial of Wallet）。

## 6. 不可篡改审计、CI 与运行态最小权限

- 登录、改密、提权、密钥变更、批量导出、资金划转与核心资源删除必须写入**独立不可篡改审计日志**（含操作人、租户、时间、IP/UA、动作、目标 ID、变更前后脱敏摘要与 `trace_id`）。
- CI 工作流严禁将不可信 PR 标题/分支名/评论原文直接展开进 `run:` shell 脚本（须通过 `env:` 变量安全读取）；生产容器禁默认 `root`/特权模式，数据库、Redis 与 MQ 严禁裸露公网。

## 检查

| 项 | 不合格信号 |
|----|------------|
| 认证/会话 | 改密后旧 Token 仍可用；`Math.random` 生验证码；OAuth `redirect_uri` 前缀匹配 |
| 越权/并发 | `ORM.update(req.body)` 批量赋值；缓存/向量库未带 `tenant_id`；先查余额再扣款无原子条件 |
| 解析/SSRF | SSRF 仅用正则匹配域名未锁解析 IP 或漏拦 IPv6；上传 SVG 同源内联打开 |
| AI / 密钥 | LLM Tool 参数允许模型传 `user_id`；文档/测试报告贴真实 `sk-*`/`AKIA*`/私钥；CI `run:` 直拼 PR 标题 |
