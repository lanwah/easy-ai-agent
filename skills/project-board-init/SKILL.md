---
version: 1.5.0
name: project-board-init
description: >-
  为仓库安装项目看板与统一任务台账：写入 .cursor/rules/project-board.mdc，
  project.md、Task_Board.md、plans/stage-*.md、plans/done.md 及配置目录。仅在用户明确要求安装、
  初始化项目看板或点名 project-board-init 时使用。
disable-model-invocation: true
compatibility: Requires Windows PowerShell 5.1+ or PowerShell 7; local config is merged by the installer.
---

# 项目看板安装（project-board-init）

本技能负责一次性初始化或经用户授权升级项目看板。安装后的仓库规则负责日常维护。默认创建根目录 `project.md`、`Task_Board.md`、`references/task-management.md`、各阶段 `plans/stage-<阶段>.md`、`plans/done.md` 和 `.cursor/rules/project-board.mdc`。

## 触发方式

仅在用户明确要求时执行，例如：

```text
按 project-board-init，给当前仓库安装项目看板
按 project-board-init，在 D:\path\to\repo 初始化项目看板
```

## 文件职责

| 文件 | 唯一职责 |
|---|---|
| `project.md` | 项目级总览：目标、阶段状态（含本阶段计划链接）、决策、风险、唯一下一步 |
| `plans/stage-<阶段>.md` | 当前阶段推进计划：目标、门禁必做、问题记录、阶段后澄清（只链接 Task ID） |
| `Task_Board.md` | 所有任务、状态与「门禁」标记的唯一权威台账 |
| `references/task-management.md` | 任务状态、依赖、验收、阶段门禁与 Git 关联规范（安装进目标仓） |
| `plans/` | 任务计划和执行过程记录，不另建平行任务台账 |
| `plans/done.md` | DONE 任务的历史归档 |
| `docs/` | 正式项目文档 |
| `.cursor/rules/project-board.mdc` | 日常看板和任务维护规则 |

导航链：`project.md` 当前阶段 → 本阶段计划 → Task_Board 任务行。所有安装本技能的项目均默认创建 `Task_Board.md` 与当前默认阶段计划骨架。

## 配置

配置合并顺序：`config.defaults.json` ← `config.local.json`。对象递归合并，数组整段替换。本机 `config.local.json` 不得进入分发包；`config.local.json.example` 仅供复制。覆盖授权不属于配置项，只能由本次命令行显式 `-Force` 提供。

默认配置：

```json
{
  "directories": {"plans":"plans","docs":"docs","doneFile":"plans/done.md","extra":[]},
  "board": {"file":"project.md","ruleFile":".cursor/rules/project-board.mdc","taskBoardFile":"Task_Board.md","taskGuideFile":"references/task-management.md"},
  "taskManagement": {"enabled":true,"idPrefix":"TASK","requireAcceptanceCriteria":true,"requireCommitForCodeTasks":true,"requireTagForMilestones":true},
  "validation": {"readOnly":true,"checkGit":true,"checkTaskReferences":true},
  "projectProfile": "standard",
  "defaultStages": ["需求采集","需求分析","概要设计","详细设计","开发","测试","发布"]
}
```

所有配置路径必须是仓库根目录下的相对路径，不允许绝对路径或 `..` 路径穿越；仓库根目录和目标路径不得经过符号链接或目录联接（Reparse Point）。`projectProfile` 支持 `simple`、`standard`、`complex`，默认 `standard`；所有规模始终创建 `Task_Board.md` 与独立阶段计划文件，规模只影响任务拆分与附加计划文档粒度，不改变唯一权威台账原则。

## 初始化流程

1. 锁定目标仓库根目录；多根工作区无法确定时先询问。
2. 探测 `project.md`、`Task_Board.md`、阶段计划、归档文件和规则文件。已有文件默认保留；发现结构冲突先报告并征求迁移/覆盖/放弃选择。
3. 先执行安装脚本 `-Preview`，展示目录、创建、跳过和覆盖清单；预览不写入。确认后执行安装。默认只创建缺失文件；只有用户明确授权覆盖并在本次命令行显式使用 `-Force` 才更新已存在文件。覆盖前自动备份到目标仓库 `.project-board-backups/<timestamp>/`。
4. 根据仓库可验证证据起草 `project.md`，不得编造业务目标或已确认决策。
5. 运行只读检查脚本，报告 ERROR/WARNING/INFO/PASS。
6. 汇报新增、跳过和更新文件，以及未解决问题。不得自动 Commit 或 Tag。

安装预览与执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "{SKILL_DIR}/scripts/Install-ProjectBoard.ps1" -RepoRoot "D:\path\to\repo" -Preview
powershell -NoProfile -ExecutionPolicy Bypass -File "{SKILL_DIR}/scripts/Install-ProjectBoard.ps1" -RepoRoot "D:\path\to\repo"
```

已有项目升级使用 `scripts/Upgrade-ProjectBoard.ps1`：默认预览，需 `-Apply` 执行。安装器会在 `.project-board/manifest.json` 记录由技能创建/更新文件的 SHA-256；升级时仅自动更新与上次托管哈希一致的文件，检测到用户修改或未纳管的同名文件则保留并报告冲突。`-Force` 才会覆盖冲突文件，覆盖前自动备份。对 `Task_Board.md` 的托管升级可叠加迁移：补齐状态历史区、在「状态」后插入「门禁」列（缺省 `否`）。

## 任务管理规则

- Task ID 使用 `TASK-001` 等格式，永久唯一，不复用。
- 状态定义、合法转换、依赖、验收、归档、阶段门禁和 Git 关联以 `references/task-management.md` 为唯一规范源；其他文件只保留摘要。
- 新任务创建时先追加唯一“创建”事件（`— -> TODO`）；后续状态变化追加“状态变更”事件，不回写历史。时间使用 ISO 8601，同一任务时间不得倒退。检查器验证创建事件、时间戳格式/顺序、状态转换、历史连续性和最新状态一致性。历史任务完全没有记录时按兼容基线接受并提示 INFO；已有部分历史但缺少创建事件时判定为 ERROR。
- DONE/CANCELLED 重新打开时，必须在历史记录中填写原因和“用户授权”依据。
- DONE 必须有交付物、验收证据、必要测试记录并写入 `plans/done.md`。
- 代码任务记录真实 Commit SHA；里程碑记录真实 Tag。Agent 不得自动创建 Commit 或 Tag。
- CANCELLED 保留原因，不进入完成归档。DONE/CANCELLED 重新打开只能回到 TODO 或 IN_PROGRESS，且必须记录原因并取得用户授权。

## 阶段门禁

- 导航：`project.md` 当前阶段 → `plans/stage-<阶段>.md` → `Task_Board.md`。
- 台账「门禁」列（`是`/`否`）为权威；阶段计划只分组链接，须与台账对齐。
- 仅当前阶段 `门禁=是` 全部为 DONE（或经用户授权 CANCELLED）才可申请放行；`门禁=否` 不挡关。
- 空关卡禁止放行，除非用户明确授权。
- 门禁满足后须用户确认再切换阶段；放行时将「阶段后澄清」编为下一阶段非门禁任务，并对「问题记录」按下一阶段目标重跑分流（升门禁 / 并入阶段后澄清 / 结转或授权 CANCELLED），在放行申请中汇报结果摘要。
- 新问题分流：非关键且不影响本阶段交付 → 只记不挡；关键但不改交付/验收 → 阶段后澄清；会改本阶段交付/验收 → Agent 可升 `门禁=是` 并写关键决策。
- 本阶段交付物或验收标准变更时：立即重扫「问题记录」，按变更后基准重新分流。
- 可提前创建下阶段任务，但不得计入本阶段门禁；未放行前「下一步」不得指向下阶段主线。
- 不得按任务完成比例推断阶段完成。

## 看板维护约束

`project.md` 保留六节且顺序固定：项目目标、当前状态、关键决策、待办、风险、下一步。当前状态须含阶段名与本阶段计划链接。待办仅作摘要并链接 `Task_Board.md`；下一步恰好一条、动词开头且可验收。关键决策只记录用户确认的内容。任务状态与门禁只能在 `Task_Board.md` 维护。

## 只读一致性检查

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "{SKILL_DIR}/scripts/Test-ProjectBoard.ps1" -RepoRoot "D:\path\to\repo"
powershell -NoProfile -ExecutionPolicy Bypass -File "{SKILL_DIR}/scripts/Test-ProjectBoard.ps1" -RepoRoot "D:\path\to\repo" -Detailed
```

检查文件结构、阶段计划链接、任务 ID/表格列数（15 列含门禁；旧 14 列兼容为 WARNING）、状态/门禁值、状态历史、当前阶段空关卡、依赖、归档和 Git 引用。Git 通过 `git rev-parse --is-inside-work-tree` 识别，兼容 Worktree。检查脚本不得写入目标仓库，不得自动修复，不得执行 Git 写操作。ERROR 表示确定性错误；WARNING 表示需要处理或核实的问题；INFO 表示兼容性提示或未执行的检查；PASS 表示未发现问题。结果 JSON 同时输出各等级计数。技能自身测试位于 `tests/`，分别在 Windows PowerShell 5.1 与 PowerShell 7 运行。

## 项目规模适配

- `simple`：少量任务，Task_Board 直接维护；仍须有当前阶段独立计划文件。
- `standard`（默认）：按模块或阶段拆分任务；只有复杂任务才建立独立附加计划。
- `complex`：按工作流/子系统建立计划文档，主台账仍统一管理任务 ID、状态、门禁和依赖。
- 三种规模均保留 `project.md`、`Task_Board.md`、阶段计划与统一任务规范；不得因项目简单而省略 Task_Board 或阶段计划。

## 安全边界

- 不覆盖已有文件，除非用户明确授权并在本次命令行显式使用 `-Force`；配置文件不得授权覆盖。
- 执行前先预览；覆盖前自动备份，备份不自动清理。
- 不修改本机配置，不分发 `config.local.json`。
- 不删除项目历史、任务、归档或自定义内容。
- 不自动 Commit、Tag、Checkout、Reset。
- 不替换其他技术栈规则，不写入用户级规则目录。
- 发现迁移可能改变历史任务编号或引用时，先生成映射报告并取得确认。
