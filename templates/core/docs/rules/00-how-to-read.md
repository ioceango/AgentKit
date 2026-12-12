<!-- agent-kit-core: {{KIT_VERSION}} -->
# 00 如何读细则

- **执行**：AI 编码工具与门禁只认 `.agents/`。冲突以 `.agents/` 为准。
- **展开**：本目录 `01`–`11` 给人与模型按需阅读，解释场景与检查清单。
- **分层**：`01`–`11` 与业务无关，换项目仍成立。产品红线、模块地图、技术栈命令只写在 `.agents/constraints.md`、`architecture.md`、`design.md` 与 `verification.md` §1.1。
- **Tokens**：不要把本目录全文塞进指针文件（`AGENTS.md` 等）。需要某条时打开对应编号文件。多模型协作场景先读 `.agents/collaboration.md` 的角色最小集。
