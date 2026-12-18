#!/usr/bin/env python3
"""Read-only repository stack, security/AI SDK detector & overlay draft generator."""
import json
import os
import shlex

IGNORE_DIRS = {
    ".git", ".agents", ".agent", "node_modules", "dist", "build", "out",
    ".next", ".nuxt", ".venv", "venv", "__pycache__", "target", "vendor",
    ".idea", ".workbuddy", ".opencode", ".claude", ".codex", ".grok", ".trae",
}
SUBPROJECT_NAMES = ("frontend", "web", "client", "backend", "server", "api", "app")
WORKSPACE_PARENTS = ("apps", "services", "packages")


def _add_unique(lst: list, val: str) -> None:
    if val and val not in lst:
        lst.append(val)


def _fmt_cmd(rel: str, cmd: str) -> str:
    return f"(cd {shlex.quote(rel)} && {cmd})" if rel else cmd


def _read_text(path: str) -> str:
    try:
        with open(path, encoding="utf-8", errors="ignore") as f:
            return f.read()
    except OSError:
        return ""


def _read_json(path: str):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return None


def _iter_scan_roots(root: str) -> list:
    roots = [("", root)]
    for sub in SUBPROJECT_NAMES:
        p = os.path.join(root, sub)
        if os.path.isdir(p):
            roots.append((sub, p))
    for parent in WORKSPACE_PARENTS:
        pp = os.path.join(root, parent)
        if not os.path.isdir(pp):
            continue
        for child in sorted(os.listdir(pp)):
            if child in IGNORE_DIRS or child.startswith("."):
                continue
            cp = os.path.join(pp, child)
            if os.path.isdir(cp):
                roots.append((f"{parent}/{child}", cp))
    return roots


def _collect_node_info(scan_dir: str, rel: str, info: dict) -> None:
    pkg = _read_json(os.path.join(scan_dir, "package.json"))
    if not isinstance(pkg, dict):
        return
    lang = "TypeScript" if os.path.isfile(os.path.join(scan_dir, "tsconfig.json")) else "JavaScript/Node.js"
    _add_unique(info["languages"], lang)
    pm = "npm"
    for lock, candidate in (("pnpm-lock.yaml", "pnpm"), ("yarn.lock", "yarn"), ("bun.lock", "bun"), ("bun.lockb", "bun")):
        if os.path.isfile(os.path.join(scan_dir, lock)) or (rel and os.path.isfile(os.path.join(os.path.dirname(scan_dir), lock))):
            pm = candidate
            break
    _add_unique(info["package_managers"], pm)
    deps = set()
    for k in ("dependencies", "devDependencies", "peerDependencies"):
        if isinstance(pkg.get(k), dict):
            deps.update(pkg[k].keys())
    if pkg.get("workspaces") or os.path.isfile(os.path.join(scan_dir, "pnpm-workspace.yaml")):
        info["is_monorepo"] = True
    maps = (
        ({"react": "React", "next": "Next.js", "vue": "Vue", "nuxt": "Nuxt", "svelte": "Svelte", "@angular/core": "Angular", "vite": "Vite"}, "ui_frameworks"),
        ({"express": "Express", "fastify": "Fastify", "@nestjs/core": "NestJS", "koa": "Koa", "hono": "Hono"}, "backend_frameworks"),
        ({"prisma": "Prisma", "@prisma/client": "Prisma", "typeorm": "TypeORM", "drizzle-orm": "Drizzle", "mongoose": "MongoDB", "pg": "PostgreSQL", "mysql2": "MySQL", "sequelize": "Sequelize"}, "databases"),
        ({"redis": "Redis", "ioredis": "Redis", "bullmq": "BullMQ", "kafkajs": "Kafka", "amqplib": "RabbitMQ", "@aws-sdk/client-s3": "S3/OSS", "ali-oss": "OSS", "@elastic/elasticsearch": "Elasticsearch"}, "middlewares"),
        ({"next-auth": "NextAuth/Auth.js", "@auth/core": "Auth.js", "better-auth": "BetterAuth", "passport": "Passport", "jsonwebtoken": "JWT", "jose": "JOSE/JWT", "@clerk/nextjs": "Clerk", "bcrypt": "bcrypt", "argon2": "Argon2"}, "auth_security"),
        ({"openai": "OpenAI SDK", "@anthropic-ai/sdk": "Anthropic SDK", "ai": "Vercel AI SDK", "@langchain/core": "LangChain", "langchain": "LangChain", "llamaindex": "LlamaIndex", "@modelcontextprotocol/sdk": "MCP SDK"}, "ai_sdks"),
    )
    for mp, key in maps:
        for d, lbl in mp.items():
            if d in deps:
                _add_unique(info[key], lbl)
    if "next" in deps or "nuxt" in deps:
        _add_unique(info["backend_frameworks"], "Next/Nuxt API")
    scripts = pkg.get("scripts") if isinstance(pkg.get("scripts"), dict) else {}
    run = "yarn" if pm == "yarn" else f"{pm} run"
    for sk in ("lint", "typecheck", "check", "test", "test:unit", "test:e2e", "e2e", "build"):
        if sk in scripts:
            _add_unique(info["commands"], _fmt_cmd(rel, f"{run} {sk}"))


def _collect_other_langs(scan_dir: str, rel: str, info: dict) -> None:
    py_txt = _read_text(os.path.join(scan_dir, "pyproject.toml")) + "\n" + _read_text(os.path.join(scan_dir, "requirements.txt"))
    if py_txt.strip():
        _add_unique(info["languages"], "Python")
        low = py_txt.lower()
        for kw, grp, lbl in (
            ("fastapi", "backend_frameworks", "FastAPI"), ("django", "backend_frameworks", "Django"),
            ("flask", "backend_frameworks", "Flask"), ("sqlalchemy", "databases", "SQLAlchemy"),
            ("psycopg", "databases", "PostgreSQL"), ("pymysql", "databases", "MySQL"),
            ("alembic", "databases", "Alembic"), ("redis", "middlewares", "Redis"),
            ("celery", "middlewares", "Celery"), ("boto3", "middlewares", "S3/OSS"),
            ("pyjwt", "auth_security", "PyJWT"), ("python-jose", "auth_security", "JOSE/JWT"),
            ("authlib", "auth_security", "Authlib/OAuth"), ("passlib", "auth_security", "Passlib"),
            ("openai", "ai_sdks", "OpenAI SDK"), ("anthropic", "ai_sdks", "Anthropic SDK"),
            ("langchain", "ai_sdks", "LangChain"), ("llama-index", "ai_sdks", "LlamaIndex"),
            ("litellm", "ai_sdks", "LiteLLM"), ("mcp", "ai_sdks", "MCP SDK"),
        ):
            if kw in low:
                _add_unique(info[grp], lbl)
        if "pytest" in low or os.path.isdir(os.path.join(scan_dir, "tests")):
            _add_unique(info["commands"], _fmt_cmd(rel, "pytest"))
        if "ruff" in low:
            _add_unique(info["commands"], _fmt_cmd(rel, "ruff check ."))
    if os.path.isfile(os.path.join(scan_dir, "go.mod")):
        _add_unique(info["languages"], "Go")
        gomod = _read_text(os.path.join(scan_dir, "go.mod")).lower()
        for kw, grp, lbl in (("gin-gonic", "backend_frameworks", "Gin"), ("labstack/echo", "backend_frameworks", "Echo"), ("gorm.io", "databases", "GORM"), ("go-redis", "middlewares", "Redis"), ("golang-jwt", "auth_security", "golang-jwt"), ("oauth2", "auth_security", "Go OAuth2")):
            if kw in gomod:
                _add_unique(info[grp], lbl)
        for cmd in ("go vet ./...", "go test ./..."):
            _add_unique(info["commands"], _fmt_cmd(rel, cmd))
    if os.path.isfile(os.path.join(scan_dir, "Cargo.toml")):
        _add_unique(info["languages"], "Rust")
        for cmd in ("cargo test", "cargo clippy"):
            _add_unique(info["commands"], _fmt_cmd(rel, cmd))
    java_txt = _read_text(os.path.join(scan_dir, "pom.xml")) + _read_text(os.path.join(scan_dir, "build.gradle"))
    if java_txt.strip():
        _add_unique(info["languages"], "Java")
        if "spring-boot-starter-security" in java_txt.lower():
            _add_unique(info["auth_security"], "Spring Security")
    for sub in ("prisma", "migrations", "alembic"):
        if os.path.isdir(os.path.join(scan_dir, sub)):
            _add_unique(info["databases"], sub)
    compose = _read_text(os.path.join(scan_dir, "docker-compose.yml")) + _read_text(os.path.join(scan_dir, "docker-compose.yaml"))
    for kw, grp, lbl in (("postgres", "databases", "PostgreSQL"), ("mysql", "databases", "MySQL"), ("redis", "middlewares", "Redis"), ("rabbitmq", "middlewares", "RabbitMQ"), ("kafka", "middlewares", "Kafka"), ("minio", "middlewares", "MinIO/S3")):
        if kw in compose.lower():
            _add_unique(info[grp], lbl)


def detect_stack(root: str) -> dict:
    info = {
        "has_code": False, "is_monorepo": False, "languages": [], "package_managers": [],
        "ui_frameworks": [], "backend_frameworks": [], "databases": [], "middlewares": [],
        "auth_security": [], "ai_sdks": [], "dirs": [], "commands": [], "ci": [],
        "recommended_profile": "cli-lib",
    }
    for rel, scan_dir in _iter_scan_roots(root):
        _collect_node_info(scan_dir, rel, info)
        _collect_other_langs(scan_dir, rel, info)
    known = set(SUBPROJECT_NAMES) | set(WORKSPACE_PARENTS) | {"src", "routes", "controllers", "domain", "cmd", "internal", "pkg", "prisma", "migrations", "alembic", "scripts", "tests"}
    for entry in sorted(os.listdir(root)):
        if entry in IGNORE_DIRS or entry.startswith("."):
            continue
        p = os.path.join(root, entry)
        if os.path.isdir(p):
            if entry in known:
                _add_unique(info["dirs"], entry)
            info["has_code"] = True
        elif entry.endswith((".ts", ".tsx", ".js", ".py", ".go", ".rs", ".java", ".sh")):
            info["has_code"] = True
            _add_unique(info["languages"], "Shell/Bash" if entry.endswith(".sh") else ("Python" if entry.endswith(".py") else ""))
    if os.path.isdir(os.path.join(root, "lib")) and any(f.endswith(".py") for f in os.listdir(os.path.join(root, "lib"))):
        _add_unique(info["languages"], "Python")
    if info["languages"]:
        info["has_code"] = True
    if os.path.isdir(os.path.join(root, ".github/workflows")):
        info["ci"].append(".github/workflows")
    if ("apps" in info["dirs"] and "packages" in info["dirs"]) or os.path.isfile(os.path.join(root, "turbo.json")):
        info["is_monorepo"] = True
    has_ui = bool(info["ui_frameworks"]) or any(d in info["dirs"] for d in ("frontend", "web", "client"))
    has_be = bool(info["backend_frameworks"]) or any(d in info["dirs"] for d in ("backend", "server", "api"))
    if info["is_monorepo"]:
        info["recommended_profile"] = "monorepo"
    elif has_ui and (has_be or info["databases"]):
        info["recommended_profile"] = "web-fullstack"
    elif has_ui:
        info["recommended_profile"] = "frontend"
    elif has_be or info["databases"]:
        info["recommended_profile"] = "backend-api"
    return info


def _format_stack_fields(info: dict) -> dict:
    has_ui = bool(info.get("ui_frameworks")) or any(d in info.get("dirs", []) for d in ("frontend", "web", "client"))
    auth_list, ai_list = info.get("auth_security", []), info.get("ai_sdks", [])
    sec_rule = "强制适用 `docs/rules/15-system-security.md`（认证令牌轮换吊销、DTO 防批量赋值、多租户全链路隔离、防绕过 SSRF"
    sec_rule += " 及 §5 LLM Tool 强注身份/RAG ACL/配额熔断）" if ai_list else "）"
    return {
        "langs": " / ".join(info["languages"]) or "待人工确认",
        "ui": " / ".join(info["ui_frameworks"]) or "未检测到（若无前端请保留零 UI 豁免）",
        "be": " / ".join(info["backend_frameworks"]) or "未检测到",
        "dbs": " / ".join(info["databases"]) or "未检测到（若无持久库豁免 docs/rules/07）",
        "mws": " / ".join(info["middlewares"]) or "未检测到（若无中间件豁免 docs/rules/13）",
        "auth": " / ".join(auth_list) or "未显式检出独立鉴权包（请人工确认会话/鉴权实现）",
        "ai": " / ".join(ai_list) or "未检测到 AI/LLM SDK",
        "sec_note": sec_rule,
        "dirs": ", ".join(f"`{d}/`" for d in info["dirs"]) or "待人工补充真实目录",
        "cmds": "\n".join(info["commands"]) if info["commands"] else "# 未自动探测到测试/构建脚本，请人工补充真实命令",
        "ui_note": "有前端 UI，适用 `docs/rules/12` 与 Playwright 端到端截图" if has_ui else "未检测到 Web UI，默认适用零 UI 豁免（如实际有 UI 请人工修正）",
        "profile": info["recommended_profile"],
    }


def _build_arch_draft(f: dict, name: str) -> str:
    return f"""# .agents/architecture.md — 系统架构与模块职责（自动探测草案，请人工复核）

> 产品名：**{name}** · 推荐场景：`{f['profile']}`。由项目维护；套件升级不会覆盖已有内容。

## 1. 已识别项目画像（自动只读扫描）

| 维度 | 已识别项 |
|------|----------|
| 语言 / 运行时 | {f['langs']} |
| 前端框架 | {f['ui']} |
| 后端框架 | {f['be']} |
| 数据库 / 迁移 | {f['dbs']} |
| 中间件 / 外部 | {f['mws']} |
| 认证 / 安全组件 | {f['auth']} |
| AI / LLM 集成 | {f['ai']} |
| 顶层关键目录 | {f['dirs']} |

## 2. 模块职责（请按真实业务边界复核补充）

| 模块或目录 | 只做 | 禁止 |
|------------|------|------|
| 入口/接口层 | DTO 白名单校验、服务端鉴权、协议响应 | 写领域规则、请求体直绑 ORM 实体、裸 SQL |
| 领域/核心层 | 业务编排、状态机、原子条件扣减、短事务 | 反向依赖框架请求对象、事务内调外部 IO |
| 数据/适配层 | 参数化读写、多租户隔离、外部 SDK 封装 | 堆砌业务判断、无分页全表扫 |

## 3. 存量纳管与适用豁免

- **存量豁免 + 增量纳管**：不为接入前的历史提交补建旧 FEAT 目录；后续新需求/缺陷按 `FEAT-001` / `BUG-001` 走确认门。
- **UI 适用性**：{f['ui_note']}。
- **系统安全基线**：{f['sec_note']}。
"""


def _build_cons_and_design_drafts(f: dict, name: str) -> tuple:
    cons = f"""# .agents/constraints.md — 能力边界与红线（自动探测草案，请人工复核）

> 产品名：**{name}** · 推荐场景：`{f['profile']}`。由项目维护；套件升级不会覆盖已有内容。

## 1. 产品与禁改边界

- 产品名：**{name}**
- 技术栈基线：{f['langs']}（后端：{f['be']}；前端：{f['ui']}；数据：{f['dbs']}；中间件：{f['mws']}；鉴权：{f['auth']}；AI：{f['ai']}）
- 安全适用声明：{f['sec_note']}。
- 禁改路径：（请人工补充生成代码、锁死历史迁移或 vendored 目录；无则保留「禁止无关大重构」）

## 2. 认证、纵深安全与数据边界（请人工确认真实红线）

- **认证与防越权**（`docs/rules/15`）：服务端权威验签并全链路（DB/缓存/MQ/向量库）隔离租户；入参必走 DTO 白名单禁 Mass Assignment；高敏安全改动禁走 S 级快通道。
- **数据、并发与中间件**：本地事务禁跨外部 HTTP/对象存储/MQ；余额/库存扣减走原子条件更新防 TOCTOU；缓存设 TTL+抖动，MQ 消费强制幂等。
- **前端与 AI 边界**（若适用）：统一走唯一 API 客户端，`NEXT_PUBLIC_/VITE_` 禁放私密密钥；LLM Tool 身份由服务端强注，禁信模型自填 `user_id`。

## 3. 配置、日志与先问再做

- URL、超时、限额、密钥一律外置配置并同步样例文件；代码、治理文档与日志严禁写入明文私钥与生产凭证。
- 引入新依赖/新中间件、破坏性 DDL 或公共 API 契约变更须先问再做。
"""
    design = f"""# .agents/design.md — 视觉与交互设计（自动探测草案，请人工复核）

> 产品名：**{name}** · 推荐场景：`{f['profile']}`。由项目维护；套件升级不会覆盖已有内容。

## 1. UI 适用性声明

- {f['ui_note']}。
- 若含 Web UI：跟随既有组件与色板，覆盖加载/空/错误/正常四态，不另起皮肤；若零 UI：保持 CLI/API 输出与错误文案克制一致。
"""
    vlocal = f"在 ⓿ 通过之后，执行以下探测到的项目验证命令（请人工复核并补齐未探测到的命令）：\n\n```bash\n{f['cmds']}\n```"
    return cons, design, vlocal


def render_detected_overlay(profile_json: str, name: str, out_dir: str) -> None:
    f = _format_stack_fields(json.loads(profile_json))
    os.makedirs(out_dir, exist_ok=True)
    arch = _build_arch_draft(f, name)
    cons, design, vlocal = _build_cons_and_design_drafts(f, name)
    for fn, body in (("architecture.md", arch), ("constraints.md", cons), ("design.md", design), ("verification-local.md", vlocal)):
        with open(os.path.join(out_dir, fn), "w", encoding="utf-8") as fp:
            fp.write(body)


def print_stack_summary(info: dict) -> None:
    print("stack detect [已识别项]:")
    for k, lbl, empty in (
        ("languages", "languages ", "未识别"), ("ui_frameworks", "ui        ", "无/未识别"),
        ("backend_frameworks", "backend   ", "无/未识别"), ("databases", "databases ", "无/未识别"),
        ("middlewares", "middleware", "无/未识别"), ("auth_security", "auth/sec  ", "未显式检出"),
        ("ai_sdks", "ai/llm    ", "无/未识别"), ("dirs", "dirs      ", "无标准顶层目录"),
    ):
        print(f"  {lbl}:", ", ".join(info.get(k, [])) or empty)
    print("  commands  :", " ; ".join(info["commands"]) or "未探测到（待人工确认）")
    print("  profile   :", info["recommended_profile"])
