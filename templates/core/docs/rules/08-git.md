<!-- agent-kit-core: {{KIT_VERSION}} -->
# 08 Git 提交规范

仓库还没有 `.git` 时，不把「未 commit」当成交付失败。一旦有 `.git`，本文件立即生效。

## 主题

```
<type>(<FEAT-NNN|BUG-NNN>): <不超过约 50 字的说明>
```

- `type`：`feat` / `fix` / `docs` / `test` / `refactor`。禁止用无编号的 `wip`、`update`、`chore` 绕过目录制。
- **骨架提交豁免**：首次初始化或升级 AgentKit 治理骨架本身（尚未建立首个业务 `FEAT-001` 时），允许使用 `chore(agent-kit): 初始化治理骨架` 或 `chore(agent-kit): 升级治理骨架至 <version>` 提交。
- 一次业务提交只对应一个编号；主题里的编号必须已有 `docs/features` 或 `docs/bug-fix` 目录。

## 分支模型与并行开发

```
main      ← 只由用户本人从 develop 提 PR 更新，agent 永不合入
 └─ develop ← 集成分支：feat / fix 经用户确认测试通过后合入
      ├─ feat/FEAT-<3位>-<slug>
      └─ fix/BUG-<3位>-<slug>
```

- 开工前必须检查 `develop` 是否存在：`git branch --list develop`（远端查 `git ls-remote --heads origin develop`）。没有就从 `main` 创建：`git checkout -b develop main`。
- 需求：`feat/FEAT-<3位>-<与目录相同的 slug>`；缺陷：`fix/BUG-<3位>-<与目录相同的 slug>`，从 `develop` 切出，一条分支只服务一个编号。
- **多会话/多迭代并行**：同一仓库同时推进两个编号时，推荐使用 `git worktree add ../<repo>-<FEAT-NNN> -b feat/FEAT-NNN-<slug> develop` 物理隔离工作区，避免切分支互相覆盖。
- 迭代提交与推送**默认落在本迭代工作分支**，禁止直接做在 `main` 或 `develop` 上。

## 合并门

- feat / fix → `develop`：**硬性门**。验证与测试报告完成后，必须等**用户确认测试通过**，才允许 `git checkout develop && git merge --no-ff <工作分支>`；合入后删除工作分支。
- 任何分支 → `main`：**禁止 agent 操作**。`main` 只能由用户本人从 `develop` 提 PR 更新；每次合入 `develop` 后主动提醒用户去提 PR。

## 回滚与禁入库清单

- 已推送提交用 `git revert`（合并提交用 `git revert -m 1 <merge-commit>`）；禁止对 `main`、`develop` force-push 或改写已推送历史。
- 禁止纳入版本库：`.env`、真实密钥、证书私钥、客户数据或业务正文、依赖目录、构建产物、日志。误提交密钥必须按轮换处理。
