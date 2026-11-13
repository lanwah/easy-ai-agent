# 初装 CHANGELOG / 版本记录检查清单

安装 `skill-rule-versioning` 后，**不得**向用户交付仅含占位英文的长久首条。

## Complex（`CHANGELOG.md`）

`## [x.y.z] - YYYY-MM-DD` 下 `### Added` 建议包含（多条 bullet，中文为主）：

1. **单元与来源**：迁入/收录路径、是否合集子技能、目录职责（若对话中有 junction、同步来源等须写明）。
2. **技能能力**：来自 `SKILL.md` `name` / `description` 的摘要（勿照抄超长 YAML）。
3. **配套文件**：`scripts/`、`templates/`、`references/` 等关键路径（脚本可列草稿，Agent 可增删）。
4. **版本门禁**：`.cursor/rules/skill-rule-versioning.mdc`、`VERSION`、`CHANGELOG.md`、主文件 `version`。

### 反例

```markdown
### Added
- Enable skill-rule-versioning; establish initial version baseline
```

### 正例（节选）

```markdown
### Added
- 迁入 easy-ai-agent 合集 `skills/cursor/load-user-cursor-rules`（Cursor 专有技能目录）。
- 技能：为项目写入极薄 `alwaysApply` 加载器……
- 配套 `templates/...`、`scripts/...` 与 `SKILL.md` / `README.md`。
- 启用 skill-rule-versioning：`VERSION` / `CHANGELOG.md` / 规则与主文件 `version: 1.0.0`。
```

## Simple（主文件文末 `## 版本记录`）

首条为**中文一句话**，涵盖能力与版本门禁，禁止长期仅留英文 baseline。

## 分工

| 来源 | 职责 |
|------|------|
| `Enable-ForProject.ps1` | 从主文件与目录扫描生成 **草稿**；识别占位 CHANGELOG 并刷新 `### Added` |
| Agent（强制） | 结合**本轮对话与仓库事实**补全/改写草稿后再汇报用户 |
