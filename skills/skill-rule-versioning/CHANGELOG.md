# Changelog

## [1.3.0] - 2026-11-13

### Added
- 安装流程强制 Agent 补全初装 `CHANGELOG` / `## 版本记录`（`references/initial-changelog-checklist.md`）；禁止长期保留英文 baseline 占位。
- `references/changelog-install-strings.json` 供脚本生成中文种子 bullet。

### Changed
- `Enable-ForProject.ps1`：扫描主文件 frontmatter 与 `scripts/`/`templates/`/`references/` 生成 Keep-a-Changelog 草稿；识别占位 `CHANGELOG` 并默认刷新 `### Added`；Simple 首条摘要优先用 `description`；新增 `-NoChangelogRefresh`。
- `SKILL.md` 安装步骤拆出「初始变更记录」与汇报要求。

## [1.2.0] - 2026-11-07

### Changed
- 复杂单元 `CHANGELOG.md` 改为 Keep-a-Changelog 风格（对齐 `project-board-init`）：`## [x.y.z] - YYYY-MM-DD` + `### Added` / `### Changed` / `### Fixed`（及可选 Safety/Compatibility/Validation）分节。
- 规则模板与本单元 `.mdc` 同步复杂日志格式约定；简单单元仍用文末 `## 版本记录` 单行摘要。
- `Enable-ForProject.ps1` 新建 Complex `CHANGELOG.md` 时写入新格式种子，不再生成单行列表。

### Added
- `SKILL.md` 安装与改文件流程中明确复杂 CHANGELOG 写法；反例补充「禁止复杂日志继续用单行列表」。

## [1.1.0] - 2026-11-06

### Added
- 支持合集与子目录嵌套版本单元：就近优先、默认不联动；门禁展示单元路径；安装可对子目录重复执行。

## [1.0.0] - 2026-11-06

### Added
- 初版：可安装 Skill；项目内规则门禁；简单/复杂版本落点；安装脚本与初始版本引导。
