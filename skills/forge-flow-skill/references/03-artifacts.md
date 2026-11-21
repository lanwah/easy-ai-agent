# 产物约定（轻量）

技能在**业务项目根**维护 `forge/`（不是本技能包目录）。若项目已有 `docs/` 且用户要求改放别处，以用户指定为准，并在 `status.md` 写明实际路径。

## 目录

```text
forge/
├── status.md
├── requirements.md
├── analysis.md
├── plan.md
└── demo/
    └── index.html
```

从本技能包 `templates/` 复制骨架后按项目填充。无法写盘时：在对话中给出完整内容并声明未落盘。

## 编号（最小集）

| 前缀 | 用途 |
|------|------|
| `RAW-xxx` | 拆分后的需求条目 |
| `Q-xxx` | 实际向用户提出的澄清题 |
| `TODO-xxx` | 计划中的开发任务（可选，也可用有序列表） |

不强制 ADR / CR / RISK / CLQ。需要决策留痕时，在 `status.md` 或 `analysis.md` 用一小节记录即可。

## 各文件最小字段

### status.md

- 项目名（若有）
- 当前阶段：`F1_Collect` / `F2_Analyze` / `F3_Demo` / `F4_Plan` / `F5_Implement`
- 阶段状态：`IN_PROGRESS` / `WAITING_USER` / `BLOCKED` / `DONE`
- 阻塞与未决（含 Q / D1）
- 唯一下一步
- 跳过记录（如有）

### requirements.md

- 原始输入区（保留原文）
- 条目表或列表：`RAW-id`、原文/摘要、分类、优先级、状态、关联 Q、来源标签

需求状态建议：`NEW` / `NEEDS_CLARIFICATION` / `CONFIRMED` / `DEFERRED` / `REJECTED`。

### analysis.md

- 范围与非目标
- 角色与主流程
- 功能清单（引用 RAW）
- 关键约束
- 验收要点
- 未决 D1 / 假设（`AI_DERIVED` / 假设须标明）

### plan.md

- 有序任务列表（可勾选）
- 依赖、完成定义（DoD）
- 与 RAW / Demo 区域的关联
- 实现证据（F5 回写：路径或简述）

### demo/index.html

- 单页优先；原生 HTML/CSS、少量 JS
- 覆盖主流程与关键信息结构
- 页内可简短注释「对应 RAW / 流程步骤」
- 非生产代码；勿放入 `src/` 冒充实现
