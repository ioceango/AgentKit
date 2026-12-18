<!-- agent-kit-core: {{KIT_VERSION}} -->
# `.agents/skills/` — 仓库技能包权威目录

本目录是 **{{PROJECT_NAME}}** 的 skill 正文唯一落点。禁止在 `.grok/skills/`、`.claude/skills/`、`.cursor/skills/` 再复制一份正文。

## 约定

- 每个技能一个子目录：`.agents/skills/<name>/SKILL.md`（YAML frontmatter + markdown 步骤）。
- 本目录只放可复用的任务包；通用规约仍写在 `.agents/*.md`。

## 已登记

| 名称 | 何时用 |
|------|--------|
| （安装 `--with-review-skill` 后出现 `code-review`） | 按本项目 `.agents/architecture.md` 分视角只读审查；结果写入该迭代 `review-report/R<NN>-<YYYY-MM-DD>.md` |

## 各工具如何发现本目录

| 工具 | 发现机制 |
|------|----------|
| OpenCode (V2) / Antigravity / Codex / Trae | 原生自动扫描仓库 `.agents/skills/<name>/SKILL.md`，零额外配置 |
| Grok Build / Grok CLI | 项目 `.grok/config.toml` 的 `[skills] paths = [".agents/skills"]` |
| Claude Code / Cursor 等 | 按官方 skills 发现机制读取或建立软链，**禁止复制正文** |
