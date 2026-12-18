<!-- agent-kit-core: 1.3.0 -->
# .agents/verification.md — 验证命令、顺序与完成定义

> 本文件规定「何时算做完」。顺序不得调换，步骤不得跳过。
> §1.1 保护区内的本栈命令由项目维护；使用 `install-agent-kit.sh --upgrade` 或 `--force-core` 升级时会自动保留保护区内容。
> 通用测试流程见 `docs/rules/06-automated-testing.md`。

## 1. 验证顺序

```bash
# ⓿ 文档合规 gate（.agents 规约 + 工具指针 + 00–15 细则 + 编号目录 + 图表防断链 + 文档明文密钥拦截）
bash scripts/verify-agent.sh
```

规则：
- ⓿ 未通过时**禁止**进入任何代码验证步骤，也禁止宣称完成。
- 任一步失败必须修复后**从该步重跑**，不得跳过继续。
- 同一问题修复 3 次仍失败（多模型轻量实现为连败 2 次），停止并上报阻塞或升级回高推理模型。
- 模块解析类错误（`Could not resolve`、`Cannot find module`、`Module not found`）为零容忍硬门禁。

### 1.1 项目验证命令（由项目维护）
<!-- agent-kit-local:start -->
在 ⓿ 通过之后，按以下顺序执行 AgentKit 本仓验证：

```bash
# ① Shell 与 Python 语法检查（安装器 + 辅助引擎 + 模板脚本 + 本仓脚本）
bash -n install-agent-kit.sh templates/core/scripts/verify-agent.sh templates/core/scripts/render-diagram.sh scripts/verify-agent.sh scripts/render-diagram.sh
python3 -m py_compile lib/kit_helper.py lib/stack_detector.py

# ② 临时目录端到端冒烟安装（验证空仓安装 + 可选开关 + 目标仓门禁通过）
TMP_TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_TEST_DIR"' EXIT
bash ./install-agent-kit.sh --root "$TMP_TEST_DIR" --name "Smoke App" --slug smoke-app --with-ci --with-review-skill
bash "$TMP_TEST_DIR/scripts/verify-agent.sh"
rm -rf "$TMP_TEST_DIR"
trap - EXIT
```

说明：
- 本项目无 Web UI，端到端验证以「临时目录真实执行 `install-agent-kit.sh` + 目标仓 `verify-agent.sh` 正反例回归」为准。
- 涉及 `verify-agent.sh` 或 `install-agent-kit.sh` 改动时，需补充对应负例验证（如未登记索引、占位符遗留、指针红线拷贝等）确认精准 `exit 1`。
<!-- agent-kit-local:end -->

## 2. 文档合规 gate 判定项

由 `scripts/verify-agent.sh` 执行：

| 判定项 | 不合规表现 |
|--------|-----------|
| `.agents/` 规约齐全 | 8 份必需文件（README / architecture / rules / constraints / workflow / verification / design / collaboration）缺失、为空或残留未替换模板变量 `{{...}}` |
| 通用细则齐全 | `docs/rules/00`–`15` 共 16 份全栈与纵深安全细则缺失或为空 |
| 自定义扩展细则 | （存在才查）`docs/rules/custom/*.md` 为空、含未完成占位标记或未登记至 `docs/rules/custom/README.md` |
| 工具指针有效 | `AGENTS.md`、`CLAUDE.md`、`.grok/rules/00-<slug>-rules.md`、`.trae/rules/00-<slug>-rules.md` 缺失、为空、未指向 `.agents/`、含 `## 关键红线摘要` 或残留 `{{...}}` 模板变量 |
| 编号目录与四文档 | 命名不合规、缺四文档任一份、文件为空、含模板未完成占位标记、未登记索引、编号重复 |
| 交接与审查文档 | 已创建的 `handoff-*.md`、`review*.md`、`review-report/*.md` 为空、含未完成占位标记，或 `handoff-*.md` 超出 80 行上限 |
| 设计图表与截图防断链 | M/L 级迭代未内嵌 `./diagrams/*.png` 且无书面豁免；`spec.md` / `plan.md` 引用的 `./diagrams/*.png` 或 `test-report.md` 表格/链接引用的 `./test-report/S<NN>-<slug>.png` 缺失或为空 |
| 文档明文密钥防泄漏 | `.agents/`、入口指针、自定义细则或 `FEAT/BUG` 文档中出现 PEM 私钥头或高置信度云/API 明文凭证（`AKIA*`、`ghp_*`、`github_pat_*`、`sk-proj-*/sk-ant-*` 等） |

全部问题项一次性汇总输出，便于一轮修完。

## 3. 测试要求

- 每个 Bug 修复至少一条回归用例，注释注明迭代编号（`BUG-NNN`）。
- 外部模型 / 付费 API 一律 mock；禁止通过弱化或删除测试断言来凑通过。
- 覆盖正常路径、边界、异常分类与可重试性、脱敏断言。
- 报告只写真实执行过的结果；未执行项显式标注为未执行。

### 3.1 端到端与编号截图（有 UI 的 FEAT / BUG 强制）

1. 跑与本迭代验收标准对应的端到端用例（优先 Playwright；MCP 未挂载时用项目内 CLI）。
2. 截图落到**该迭代目录下的 `test-report/` 子目录**（与 `./diagrams/` 设计图表目录分离）：

```
docs/features/FEAT-00X-<slug>/
├── spec.md / plan.md / checklist.md / test-report.md
├── diagrams/                  # 设计阶段 PNG（架构/时序/流程图，M/L 级）
└── test-report/               # 验收阶段 UI 截图（S01-*.png 起）
```

3. 文件名匹配 `S<2位序号>-<英文短slug>.png`，序号从 `S01` 起连续，覆盖主路径与至少一条失败/边界路径。
4. `test-report.md` 必须用表格引用全部编号截图并标注覆盖的 AC。
5. **豁免**：零 UI 迭代（纯后端 / 纯 CLI / 纯文档）在 `checklist.md` 与 `test-report.md` 写明豁免理由并获确认即可。

## 4. 完成定义（DoD）

- [ ] 编号目录存在且命名合规，四份文档齐全且无未完成标记
- [ ] `spec.md`、`plan.md`（M/L 级含 `./diagrams/*.png`）已获用户确认
- [ ] `checklist.md` 全部勾选（不适用项写明豁免理由并获确认）
- [ ] 对应索引表已登记本迭代并更新状态
- [ ] `bash scripts/verify-agent.sh` 通过
- [ ] §1.1 中由项目声明的代码验证已真实执行并通过
- [ ] 有 UI 则端到端通过，截图已落入 `test-report/` 且在 `test-report.md` 按编号引用
- [ ] `test-report.md` 附真实命令输出摘要，结论为通过或有条件通过
- [ ] 新增/变更配置已写入配置样例文件（若有）
- [ ] 架构/图表/对外用法变化已同步 `.agents/architecture.md` 与项目级 `README.md`

以上任一项未达成，不得宣称完成。
