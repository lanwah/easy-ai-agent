# Changelog

## [1.0.0] - 2026-11-13

### Added
- 迁入合集 `easy-ai-agent/agents/cursor/rules`（Cursor 用户级规则正文；原 `lazy-project-rules` / 本机 `%USERPROFILE%\.cursor\rules` 同步来源）。
- 规则集职责：面向 Agent 的 DRY、Web 假值判断、CodeGraph `projectPath`、协调运行薄门禁等可版本化 `.mdc`；计划以 junction 指向本目录供 Cursor 读取。
- 规则文件：`coding-principles.mdc`、`web-nullish-vs-zero.mdc`、`codegraph-project-path.mdc`、`agent-coordinator-runtime.mdc`；可选 `codegraph-project-path.local.mdc`（见 `.example`）。
- 配套 `references/codegraph-project-paths.md` 与 `README.md`（含安装方式 A/B/C）。
- 启用 skill-rule-versioning 版本门禁：`.cursor/rules/skill-rule-versioning.mdc`、`VERSION`、`CHANGELOG.md`；`README.md` frontmatter `version: 1.0.0` 与 `VERSION` 对齐（嵌套于合集根，版本独立）。
