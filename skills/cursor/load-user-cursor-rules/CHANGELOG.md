# Changelog

## [1.0.0] - 2026-11-13

### Added
- 迁入 easy-ai-agent 合集 `skills/cursor/load-user-cursor-rules`（Cursor 专有技能目录）。
- 技能：为项目写入极薄 `alwaysApply` 加载器，令 Agent 读取并遵守 `%USERPROFILE%\.cursor\rules\*.mdc`，不把用户规则正文复制进仓库。
- 配套 `templates/load-user-cursor-rules.mdc`、`scripts/Enable-ForProject.ps1` 与 `SKILL.md` / `README.md`（含本机 junction 示例）。
- 启用 `skill-rule-versioning`：`.cursor/rules/skill-rule-versioning.mdc`、`VERSION`、`CHANGELOG.md`；`SKILL.md` frontmatter `version: 1.0.0`。
