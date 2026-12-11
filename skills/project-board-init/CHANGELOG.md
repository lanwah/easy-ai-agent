# Changelog

## [1.5.0] - 2026-12-11

### Added
- 「问题记录」重识别：阶段放行确认时按下一阶段目标/交付/验收重跑三路分流（升门禁、并入阶段后澄清、结转问题记录或授权 CANCELLED），放行申请须汇报结果摘要。
- 本阶段交付物或验收标准变更时，立即重扫「问题记录」，不得等放行。

### Changed
- `references/task-management.md`、`templates/project-board.mdc`、`templates/stage-plan.md`、`templates/Task_Board.md`、`SKILL.md`、`README.md`：放行步骤与分流说明同步纳入重识别义务。

## [1.4.0] - 2026-12-11

### Added
- 阶段门禁：`Task_Board.md` 新增「门禁」列（`是`/`否`）；仅当前阶段门禁必做收口（DONE 或授权 CANCELLED）才可申请放行。
- 三层导航：`project.md` 当前阶段 → `plans/stage-<阶段>.md` → Task_Board 任务行；安装时按 `defaultStages` 创建阶段计划骨架。
- 新问题分流：非关键且不影响本阶段交付只记不挡；关键但不改交付/验收进「阶段后澄清」；会改本阶段交付/验收可由 Agent 升门禁并写关键决策。
- 放行须用户确认；放行时将「阶段后澄清」编为下一阶段非门禁任务；空关卡禁止放行除非用户授权。
- 升级迁移：`Task_Board.md` 可叠加插入「门禁」列（缺省 `否`）；检查器兼容旧 14 列并 WARNING。
- 检查器校验阶段字段、本阶段计划链接、门禁值、以及当前阶段空关卡/门禁收口 INFO。

### Changed
- 废止「阶段与任务完全独立、不得按任务推断阶段」：改为门禁收口模型（仍禁止按完成比例推断）。
- `project.md` / 规则模板要求「当前状态」含阶段名与本阶段计划链接；所有规模均须独立阶段计划文件。

### Validation
- Windows PowerShell 运行 `tests/Run-Tests.ps1`：Tests passed: 24; failed: 0。

## [1.3.3] - 2026-11-07

### Changed
- `.cursor/rules/skill-rule-versioning.mdc`：对齐 skill-rule-versioning 1.2.0 模板，复杂单元 CHANGELOG 明确要求 Keep-a-Changelog 分节写法。

## [1.3.2] - 2026-11-07

### Fixed
- `Test-ProjectBoard.ps1`：每项一旦具有状态历史，必须以唯一的 `创建`（`— -> TODO`）事件开头；禁止从状态变更事件开始或重复创建事件。
- `Test-ProjectBoard.ps1`：状态历史时间戳必须符合 ISO 8601 日期时间格式且可解析；同一任务的时间顺序不得倒退。
- `ProjectBoardConfig.ps1`：新增 Reparse Point 路径检查；安装器与检查器拒绝仓库根目录或仓库内目标路径经过符号链接/目录联接，Manifest 托管路径也执行同样检查。
- `tests/Run-Tests.ps1`：增加缺少创建事件、重复创建事件、非法时间戳、时间倒退及 Junction 路径边界回归测试。

### Validation
- 完成静态结构、版本元数据、JSON、文档一致性及 ZIP 完整性检查。
- Windows PowerShell 5.1.26100 与 PowerShell 7 分别运行 `tests/Run-Tests.ps1`：均为 Tests passed: 21; failed: 0。

## [1.3.1] - 2026-11-07

### Fixed
- `Upgrade-ProjectBoard.ps1`：改用 hashtable 命名 splat 调用安装器，修复数组 splat 把 `-ConfigDefaultsPath` 等当成位置参数导致升级预览失败。
- `Install-ProjectBoard.ps1`：规划托管文件时先快照 `$map.Keys`，避免 `migrate-merge` 改写内容时触发 “Collection was modified”。
- `Test-ProjectBoard.ps1`：重开 DONE/CANCELLED 的 ERROR 文案包含「用户授权」，与检查规则及集成测试断言一致。
- `tests/Run-Tests.ps1`：重开场景的状态历史按行拼接，避免两行粘成一行触发列数误报。

## [1.3.0] - 2026-11-07

### Added
- Task_Board.md 新增追加式状态变更记录，记录任务创建、状态变化、时间、原因与用户授权依据。
- 检查器验证状态转换合法性、历史连续性、最新历史状态与当前台账状态一致；DONE/CANCELLED 重新打开仅允许回到 TODO/IN_PROGRESS 且必须有用户授权记录；无历史的旧任务按兼容基线接受并提示 INFO。
- 新增 `projectProfile`：simple / standard / complex，默认 standard；所有规模均保留 Task_Board.md，规模只影响计划拆分粒度。
- 安装器生成 `.project-board/manifest.json`，记录技能托管文件 SHA-256、技能版本和项目规模。
- 检查报告增加 ERROR / WARNING / INFO / PASS 计数，并明确严重级别语义。

### Changed
- 升级脚本改为版本感知、manifest 驱动：预览展示来源版本、目标版本、文件操作和冲突。
- 升级时自动更新哈希未变化的托管文件；用户修改过或未纳管的文件默认保留并报告冲突。
- 只有显式 `-Force` 才覆盖冲突文件；所有替换仍先备份。
- README、SKILL、任务规范与项目规则同步状态历史、规模适配和升级规则。

### Compatibility
- 已有任务台账没有状态历史时不强制补造历史，作为历史基线接受并输出 INFO。
- 旧安装项目没有 manifest 时，升级默认只创建缺失文件；已有文件列为未纳管冲突，需审核后显式 `-Force` 才覆盖。
- `Task_Board.md` 对 simple / standard / complex 项目均为必需文件。

### Validation
- 完成 ZIP 结构、JSON 配置、版本元数据和脚本静态结构检查。
- 当前执行环境未安装 Windows PowerShell 5.1 / PowerShell 7；需在两种 Windows PowerShell 环境分别运行 `tests/Run-Tests.ps1`。

## [1.2.1] - 2026-11-07

### Fixed
- `tests/Run-Tests.ps1`：不再在 `param()` 默认值里依赖可能为空的 `$PSScriptRoot`，改为脚本体内解析，必要时可显式传 `-SkillDir`。
- `Test-ProjectBoard.ps1`：在 `$ErrorActionPreference=Stop` 下安全调用 git；非 Git 目标不再因 stderr `fatal:` 变成终止错误，集成测试可跑通。

## [1.2.0] - 2026-11-07

### Added
- 安装器新增 `-Preview` 只读预览，先完成路径、模板、目标类型及路径冲突预检查，再进入写入阶段。
- 覆盖文件前自动备份至目标仓库 `.project-board-backups/<timestamp>/`，备份保留且不自动清理。
- 新增 `Upgrade-ProjectBoard.ps1`：默认预览，显式 `-Apply` 执行；覆盖已有文件还需显式 `-Force`。
- 新增无 Pester 依赖的 `tests/Run-Tests.ps1` 集成测试入口。
- 检查器新增任务表格列数、任务 ID 格式和任务类型检查，并增加 INFO 结果级别。

### Changed
- `-Force` 仅由本次命令行参数决定；配置文件中的 `init.force` 不再具有授权作用。
- 移除未被脚本执行的 `init.fillFromRepo` 配置项，项目内容填充职责由 Agent 按技能说明执行。
- 移除 README 对外部 `local-config-convention` 技能的强制依赖，改为内置配置说明。
- 明确 `references/task-management.md` 为任务管理规范唯一来源，其他文档只保留摘要。
- 检查器通过 `git rev-parse --is-inside-work-tree` 识别仓库，支持 Git Worktree。
- 规则模板的检查脚本路径改为安装时注入实际技能目录。
- 强化配置路径合法性与仓库根目录边界校验。

### Safety
- 预览模式不创建目录、文件或备份。
- 初始化默认只创建缺失文件；已有文件默认跳过。
- 升级/覆盖前自动备份；不自动清理备份，不执行 Git 写操作。

### Validation
- 已完成静态审查与压缩包结构检查。
- 当前执行环境未安装 Windows PowerShell 5.1 / PowerShell 7；需在 Windows 环境运行 `tests/Run-Tests.ps1` 完成实机验证。

## [1.1.2] - 2026-11-06

### Fixed
- 修正 `SKILL.md` Frontmatter 中 `version` 与 `name` 被错误拼接的问题，确保 YAML 元数据可被正确解析。

### Changed
- 将技能版本统一升级至 `1.1.2`，同步更新 `SKILL.md`、`VERSION` 与变更记录。

## [1.1.1] - 2026-11-01

### Fixed
- `Test-ProjectBoard.ps1` 以 UTF-8 BOM 保存并拆分可读函数，修复 Windows PowerShell 5.1 解析中文失败。
- `taskManagement` / `validation` 配置项接入检查器（enabled、idPrefix、验收/Commit/Tag 要求、checkGit、checkTaskReferences）。
- 安装时把 `references/task-management.md` 写入目标仓库；台账与规则链接仓库内副本。
- 规则中的检查命令改为技能目录路径，不再误指目标仓 `scripts/`。
- Install/Test 共用 `ProjectBoardConfig.ps1`，消除双份合并实现。
- `.gitignore` 忽略 `.codegraph/` 与 `.vscode/`。

## [1.1.0] - 2026-11-01

### Added
- 所有项目初始化时默认创建根目录 `Task_Board.md`。
- 新增统一任务状态、永久 Task ID、依赖、验收和归档规范。
- 新增 `references/task-management.md`。
- 一致性检查覆盖任务 ID、状态、依赖、归档和 Git Commit/Tag 引用。
- 增加只读检查结果分类和详细报告选项。

### Changed
- `project.md` 作为项目总览，任务状态以 `Task_Board.md` 为唯一权威来源。
- 安装器自行递归合并 defaults/local 配置，避免缺少外部合并脚本时忽略本机配置。
- 配置路径增加相对路径校验，拒绝绝对路径和 `..` 路径穿越。
- README 保留原有安装、校验及配置常用命令，并补充任务管理说明。

### Safety
- 默认不覆盖已有文件；不自动 Commit、Tag 或修复检查问题。
- `config.local.json` 不纳入分发。
