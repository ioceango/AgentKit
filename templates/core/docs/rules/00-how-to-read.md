<!-- agent-kit-core: {{KIT_VERSION}} -->
# 00 如何读与扩展细则

- **执行与优先级**：AI 编码工具与门禁以 `.agents/` 为执行口。生效优先级：`.agents/constraints.md`（项目硬红线） > `docs/rules/custom/*`（项目扩展细则） > `.agents/rules.md` & `docs/rules/01–15`（通用细则）。
- **展开**：`01`–`15` 覆盖全栈通用工程与纵深安全准则（含前端 `12`、中间件 `13`、API 契约 `14`、全栈系统安全 `15`），供人与模型按任务命中**单篇按需打开**。
- **分层**：`01`–`15` 属 Core，换项目仍成立（无 UI/无库/无中间件/纯本地 CLI 按各篇开头适用说明豁免）；**禁止直接修改 `00–15`**，否则升级会被覆盖。
- **用户扩展规则**：短红线写 `.agents/constraints.md`；项目专题长细则（及对 `01–15` 的特例覆盖）放 `docs/rules/custom/` 并登记于 `docs/rules/custom/README.md`（永不覆盖，门禁校验非空、无占位与已登记）；多步骤 SOP 放 `.agents/skills/<name>/SKILL.md`。
- **Tokens**：禁止把本目录全文塞进指针文件（`AGENTS.md` 等）。分阶段/多模型协作先读 `.agents/collaboration.md` §2 的角色最小集。
