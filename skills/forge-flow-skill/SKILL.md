---
name: forge-flow-skill
version: 1.0.2
disable-model-invocation: true
description: >-
  软件速构（forge-flow）：从想法到可交付实现的轻量开发流——需求采集、快速分析与成组澄清、
  轻量 HTML Demo、开发计划/TodoList、按计划改生产代码。澄清采用 D1/D2/D3：非阻塞非关键先记入
  status/analysis 本轮不问，仅对影响当前阶段出口的关键 D1/D2 每批 3–5 题成组提问（首选卡片）。
  用户点名 forge-flow / forge-flow-skill / 软件速构，或说「用 forge 流程」「轻量开发流」时使用。
  需要完整前期文档与基线时改用 software-predev-workflow-skill；UI 1:1 跟稿时联动 demo-implement-design。
---

# Forge Flow（软件速构）1.0.2

权威版本见根目录 `VERSION`；变更见 `CHANGELOG.md`。本文件是阶段调度与通用规则入口。

## 边界

| 场景 | 用谁 |
|------|------|
| 快速从需求走到可交付实现 | **本 Skill** |
| 正式 SRS / 概要·详细设计 / 评审基线 / 风险与多台账 | `software-predev-workflow-skill` |
| F5 中 UI 需 1:1 还原设计稿/截图/本地 demo | 读取并遵循 `demo-implement-design` |

不做：P0 重初始化、完整 SRS、概要/详细设计文档、风险三层、一致性强制检查、正式 Demo Git 基线。

## 参考读取映射

| 阶段/动作 | 必读 |
|-----------|------|
| 任一阶段推进 | [references/01-stages.md](references/01-stages.md)、[references/03-artifacts.md](references/03-artifacts.md) |
| 需求澄清、选项提问 | [references/02-clarification.md](references/02-clarification.md) |
| 初始化产物骨架 | 从 [templates/](templates/) 复制到业务项目 `forge/` |

## 手动触发

识别但不限于：`forge-flow`、`forge-flow-skill`、用 forge 流程、轻量开发流、forge 采集/分析/Demo/计划/实现。触发后若缺项目名或目标，只问最关键的一项。不得因普通闲聊擅自推进阶段。

## 阶段一览

1. **F1_Collect** — 需求采集（原文 + `RAW-xxx`）
2. **F2_Analyze** — 轻量分析（`analysis.md`，非完整 SRS）
3. **F3_Demo** — 轻量可交互 HTML（`forge/demo/index.html`）
4. **F4_Plan** — 开发计划 / TodoList（`plan.md`）
5. **F5_Implement** — 按计划改**生产代码**并回写证据

细则与入口/出口条件见 [references/01-stages.md](references/01-stages.md)。

## 目标项目产物

业务项目根目录：

```text
forge/
├── status.md
├── requirements.md
├── analysis.md
├── plan.md
└── demo/
    └── index.html
```

能写盘则写；不能则对话内交付并声明未落盘。编号最小集：`RAW` / `Q` / 可选 `TODO`。

## 不可违反原则

1. 原始需求保留原文，不以摘要替代原文归档。
2. 区分 `USER_ORIGINAL`、`USER_CLARIFICATION`、`USER_CONFIRMED_DECISION`、`ASSISTANT_SUGGESTION`、`AI_DERIVED`。
3. 推荐 ≠ 批准；D1 未确认不得推进依赖步骤。
4. 不臆造业务规则、数值、测试结果或未发生的提交。
5. `forge/demo/` 不是生产代码；F5 只改业务源码。
6. 跳过阶段须用户明确要求，并记入 `status.md`。

## 每轮执行协议

1. **恢复**：读 `forge/status.md`（及当前阶段相关文件）。
2. **意图**：采集 / 澄清 / 分析 / Demo / 计划 / 实现 / 查询 / 结束。
3. **最小修改**：只改本轮涉及文件；保留编号与原文。
4. **澄清门禁**：按 [references/02-clarification.md](references/02-clarification.md) 分流——非阻塞非关键先记入 status/analysis、本轮不问；仅影响当前阶段出口的关键 D1/D2 成组提问（默认每批 3–5；**首选卡片**）。
5. **反馈**：列出改动文件、阶段、未决与下一步；未写盘须说明。

## 澄清要点（摘要）

- **硬规则**：非阻塞、非关键决策先记入 `status`/`analysis`，本轮不提问；仅对影响当前阶段出口的关键 D1/D2 成组提问。
- D1 影响出口时必须确认；D2 不影响出口则先记后延；D3 推导并披露、不主动问。
- 先分析再提问；不重复已确认内容；允许部分回答。
- 完整规则以 [references/02-clarification.md](references/02-clarification.md) 为准。

## 每轮响应

简洁说明：处理结果、阶段状态、未决/阻塞、下一步。简单事项不重复整套规范。
