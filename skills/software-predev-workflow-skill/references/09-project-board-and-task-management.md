# 09 项目看板与任务管理规范（V2.7）

## 1. 分层与委托（强制）

自 V2.7 起，**执行层看板与任务台账委托合集内 `project-board-init`（要求 ≥ 1.5.0）**。本技能不再维护平行的 `project.md` / `Task_Board.md` / `plans/done.md` schema，也不再自造门禁列或阶段计划格式。

| 层 | 权威 | 内容 |
|---|---|---|
| 执行层 | `project-board-init` 安装产物与其规范 | `project.md`、`Task_Board.md`（含「门禁」列）、`plans/stage-<阶段>.md`、`plans/done.md`、目标仓 `references/task-management.md`、`.cursor/rules/project-board.mdc`；日常维护与只读结构检查以该技能为准 |
| 审批/基线层 | 本技能 `Project_Status.md` + `docs/` | 阶段评审态、用户批准、`APPROVED` / `BASELINED`、专业台账（RAW/Q/ADR/CR/RISK/AC）、Demo 双重批准与正式基线 Tag |

导航链（执行层）：`project.md` 当前阶段 → `plans/stage-<阶段>.md` → `Task_Board.md` 任务行。

详细字段、状态转换、状态历史、「门禁」列、放行条件、新问题分流与「问题记录」重识别，一律以目标仓中由 `project-board-init` 安装的 `references/task-management.md` 及该技能包 `SKILL.md` 为准；本文件只规定与本工作流的边界叠加。

## 2. 两层边界（不可违反）

1. **门禁放行 ≠ 阶段批准 / 基线。** 当前阶段 `门禁=是` 全部 `DONE`（或经用户授权 `CANCELLED`）且用户确认后，可更新 `project.md` 阶段与计划链接，并同步在 `Project_Status.md` 记录阶段推进事实；不得因此将阶段标为 `APPROVED` 或 `BASELINED`。
2. **任务 DONE ≠ 评审通过。** 不得因本阶段任务全 DONE 自动进入 `REVIEW_PENDING`、`APPROVED` 或 `BASELINED`。评审、批准、基线仍按 `05-review-and-baseline.md`。
3. **不得按完成比例推断阶段完成。** 执行层只按门禁收口；审批层只按交付物、检查表与用户明确批准。
4. **专业台账优先。** TASK 可关联 RAW/Q/ADR/CR/RISK/AC 与 Git Commit/Tag，但不替代专业台账；TASK DONE 不自动关闭 CR 或 RISK。
5. **空关卡。** 无 `门禁=是` 任务时禁止放行，除非用户明确授权空关卡；授权须记入关键决策或 `Project_Status` 备注。

## 3. 初始化与升级（委托安装器）

### 3.1 新项目

P0 在创建 `docs/` 骨架与专业台账的同时，**必须**按 `project-board-init` 流程安装执行层看板：

1. 锁定仓库根目录。
2. 先 Preview，再经用户确认后 Install（默认不覆盖已有文件；覆盖须用户明确授权且命令行显式 `-Force`）。
3. 不得用手拷本技能包旧版 `templates/project.md` / `Task_Board.md` / `done.md` 代替安装器。
4. 安装完成后运行该技能的只读检查脚本，再按本技能 `10-project-consistency-check.md` 做审批层与专业台账叠加检查。

推荐命令（将 `{SKILL_DIR}` 换为合集内 `project-board-init` 目录）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "{SKILL_DIR}/scripts/Install-ProjectBoard.ps1" -RepoRoot "<RepoRoot>" -Preview
powershell -NoProfile -ExecutionPolicy Bypass -File "{SKILL_DIR}/scripts/Install-ProjectBoard.ps1" -RepoRoot "<RepoRoot>"
powershell -NoProfile -ExecutionPolicy Bypass -File "{SKILL_DIR}/scripts/Test-ProjectBoard.ps1" -RepoRoot "<RepoRoot>"
```

### 3.2 已有项目

1. 先只读扫描是否已有 `project.md`、`Task_Board.md`、阶段计划、`plans/done.md`、旧 V2.4 schema 或其它任务系统。
2. 存在冲突或旧 schema 时，先报告差异与迁移建议；未经用户确认不得覆盖、重编号、合并或删除。
3. 获准后优先使用 `project-board-init` 的 `Upgrade-ProjectBoard.ps1`（默认 Preview，显式 `-Apply` 才写入；冲突需 `-Force`）。
4. 升级后核对：门禁列、阶段计划链接、`Project_Status` 与 `project.md` 当前阶段是否一致；不一致只报告，不自动修复。

## 4. 与 Project_Status 的同步

| 事件 | 执行层 | 审批层 |
|---|---|---|
| 门禁收口且用户确认放行 | 更新 `project.md` 阶段与本阶段计划链接；按规范将「阶段后澄清」编入下阶段非门禁任务并对「问题记录」重识别 | 在 `Project_Status.md` 记录阶段切换事实与时间；阶段工作流状态按实际仍为进行中或进入评审准备，**不**自动 `APPROVED` |
| 提交阶段评审 | 可新增/更新评审类任务，但不以任务代替评审包 | `Project_Status` → `REVIEW_PENDING`；准备评审包 |
| 用户明确批准 | 可记关键决策摘要（链接 ADR/批准记录） | 记录批准范围/版本；满足条件后 `APPROVED` / `BASELINED` |
| 交付物或验收标准变更 | 立即按 `project-board-init` 重扫「问题记录」并调整门禁 | 同步影响分析；必要时建 CR |

`project.md`「当前状态」须含阶段名与本阶段计划链接，并与 `Project_Status` 的当前阶段名称可核对；发生冲突时先报告，以审批证据与用户决定为准，不得静默改写任一侧。

## 5. 工作流叠加字段约定

执行层 Task_Board 列与状态枚举以 `project-board-init` 为准（含 `REVIEW` 任务状态、「门禁」、状态历史「创建」事件等）。

本工作流额外要求（写入 TASK 关联或专业台账，不改写对方 schema）：

- 凡进入正式需求/设计追踪的工作，TASK 应能关联到 RAW/Q/ADR/CR/RISK/AC 编号（可写在交付物/验收说明或项目约定扩展列；不得因关联需要自造第二套台账）。
- 需求类工作仍先登记 RAW；建议不自动变 TASK。
- 风险权威记录仍在 `docs/00_Project_Management/Risk_Register.md`（见 `11-risk-management.md`）。

若项目仍使用 V2.4 旧 Task_Board（无门禁列、旧类型枚举），标记兼容债：报告 WARNING，引导经用户授权升级到 `project-board-init` ≥ 1.5.0；升级前不得假装已具备门禁放行能力。

## 6. 每轮闭环

1. 恢复：读取 `project.md`、当前阶段计划、`Task_Board.md`、`plans/done.md`、`Project_Status.md` 与相关专业台账。
2. 判断是否需新增/更新 TASK；状态与门禁只在 `Task_Board.md` 维护；阶段计划只链接与分组。
3. 实质 TASK/阶段变化后：先按 `project-board-init` 检查器做执行层只读检查（可访问时）；再按 `10-project-consistency-check.md` 做审批层与专业台账检查。
4. 反馈：实际修改文件、门禁收口情况、`Project_Status`、阻塞、待用户决定、检查结果、唯一下一步。不能写入时标记待保存。

## 7. 禁止事项

- 禁止在本技能包内复制/演进与 `project-board-init` 平行的看板模板作为新项目权威源。
- 禁止 Agent 自动 Commit、Tag、Checkout、Reset。
- 禁止用门禁放行或任务完成伪造用户批准或正式基线。
- 禁止在未安装/未升级执行层看板时声称已按 V2.7 门禁模型管理阶段。
