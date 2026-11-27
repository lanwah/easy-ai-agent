# Changelog

## [1.0.2] - 2026-11-27

### Changed
- `codegraph-project-path.mdc`：强化 `codegraph_explore` 参数硬约束——`arguments` 必含非空 `query`，明确禁止 `question`/`prompt`/`q`/`text` 等别名；要求本会话首次调用前 Read MCP 描述符；补「传 question 导致 `query must be a non-empty string`」的 BAD 示例（对应实踩坑）。

## [1.0.1] - 2026-11-25

### Added
- `ask-question-ui.mdc`：有疑问须用 AskQuestion 卡片 UI；每轮集中 1～5 题；禁止正文编号列表代替选项。

## [1.0.0] - 2026-11-13

### Added
- 迁入合集 `easy-ai-agent/agents/cursor/rules`（Cursor 用户级规则正文；原 `lazy-project-rules` / 本机 `%USERPROFILE%\.cursor\rules` 同步来源）。
- 规则集职责：面向 Agent 的 DRY、Web 假值判断、CodeGraph `projectPath`、协调运行薄门禁等可版本化 `.mdc`；计划以 junction 指向本目录供 Cursor 读取。
- 规则文件：`coding-principles.mdc`、`web-nullish-vs-zero.mdc`、`codegraph-project-path.mdc`、`agent-coordinator-runtime.mdc`；可选 `codegraph-project-path.local.mdc`（见 `.example`）。
- 配套 `references/codegraph-project-paths.md` 与 `README.md`（含安装方式 A/B/C）。
- 启用 skill-rule-versioning 版本门禁：`.cursor/rules/skill-rule-versioning.mdc`、`VERSION`、`CHANGELOG.md`；`README.md` frontmatter `version: 1.0.0` 与 `VERSION` 对齐（嵌套于合集根，版本独立）。
