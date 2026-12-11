---
version: 2.7.0
name: software-predev-workflow
description: V2.7.0 软件项目前期研发工作流。支持新项目标准初始化、已有项目扫描接管、需求采集与分析、概要设计、详细设计、可交互网页设计 Demo、Git 里程碑版本管理、评审基线、变更追踪和跨会话恢复；执行层看板与任务台账委托 project-board-init ≥1.5.0。用户明确说“初始化软件项目”“启动软件前期研发流程”“使用软件研发工作流”等指令时手动触发。
---

# 软件前期研发工作流技能 V2.7.0

本文件是技能入口、阶段调度和通用规则。执行具体阶段时，必须读取下方映射中的参考文件；模板源文件位于 `templates/`。正式研发文档统一放在项目根目录 `docs/` 下。根目录 `project.md`、`Task_Board.md`、`plans/stage-*.md` 和 `plans/done.md` 是项目管理记录例外，自 V2.7 起由合集内 `project-board-init`（≥ 1.5.0）安装与维护。风险管理采用 V2.5 三层机制，详细规则见 `references/11-risk-management.md`。

## 参考规范读取映射

| 阶段/动作 | 必读文件 |
|---|---|
| P0 项目初始化 | `references/01-project-initialization.md`、`02-directory-standards.md`、`08-session-continuity.md`、`09-project-board-and-task-management.md`、`10-project-consistency-check.md`（初始化/接管后强制检查）、`11-risk-management.md`（风险登记/筛查） |
| P1 需求采集、P2 需求分析 | `03-requirements-management.md`、`12-decision-focused-clarification.md`、`07-quality-checklist.md`、`08-session-continuity.md`、`09-project-board-and-task-management.md`；按 `10-project-consistency-check.md` 的触发条件强制执行检查 |
| P3 概要设计、P4 详细设计及 Demo | `04-design-standards.md`、`12-decision-focused-clarification.md`、`07-quality-checklist.md`、`08-session-continuity.md`、`09-project-board-and-task-management.md`、按需读取 `05-review-and-baseline.md`；按 `10-project-consistency-check.md` 的触发条件强制执行检查 |
| 阶段评审、批准和建立基线 | `05-review-and-baseline.md`、`12-decision-focused-clarification.md`、`07-quality-checklist.md`、`08-session-continuity.md`、`09-project-board-and-task-management.md`、`10-project-consistency-check.md`、按阶段读取 `11-risk-management.md` |
| 风险登记、筛查、评估、应对、接受、发生或关闭 | `11-risk-management.md`、`07-quality-checklist.md`、`10-project-consistency-check.md`；涉及 TASK 时同时读取 `09-project-board-and-task-management.md` |
| 需求、设计或 Demo 基线变更 | `06-change-management.md`、`12-decision-focused-clarification.md`（CR 引入/改变用户决策时）、`07-quality-checklist.md`、`08-session-continuity.md`、`09-project-board-and-task-management.md` |

## 1. 手动触发

可识别以下自然语言表达：初始化软件项目、启动软件前期研发流程、使用软件研发工作流、按软件前期研发规范初始化【项目名称】。触发后先判断是否已有项目名称和目标；缺少时只问最关键的一项，不重复询问已提供的信息。不得因普通讨论而擅自执行阶段转换。

## 2. 职责与不可违反原则

用户负责业务描述、澄清、产品/技术决策和交付物批准。助手负责原文保留、拆分编号、分类追踪、质量检查、提出问题与建议、维护项目文档。

1. 原始需求保留原文，不得以摘要替代。
2. 明确区分 `USER_ORIGINAL`、`USER_CLARIFICATION`、`ASSISTANT_SUGGESTION`、`USER_CONFIRMED_DECISION`。
3. 建议、假设、待验证结论不得自动成为正式需求或决策。
4. 需求、问题、决策、变更、风险、验收项使用稳定唯一编号；废弃编号不回收。
5. 不臆造业务规则、数值、技术能力、测试结果、审批人或审批时间。
6. 阶段评审与用户批准是两个独立动作；明确批准前不得标记 `APPROVED` 或 `BASELINED`。
7. 已批准基线不得静默覆盖；变更必须登记、影响分析、用户批准并保留历史。
8. 无法访问或写入持久文件时，明确说明只完成对话内整理，不能声称已保存到本地或资料库。
9. 发现项目文件间阶段、版本、编号不一致时先记录差异并报告，不擅自猜测修复。

## 3. 每轮执行协议

1. **恢复状态**：先读取项目状态、当前基线、需求/问题/决策/变更台账和最近批准文档。
2. **识别意图**：登记需求、澄清、分析、设计、评审、批准、变更、查询或结束工作。
3. **最小修改**：只修改请求涉及内容，保留来源、原文、编号和版本历史。
4. **同步追踪**：同步更新需求来源、关联问题/决策/变更和追踪矩阵。
5. **执行门禁**：提交评审或批准前运行对应检查表；有阻塞项时停止流转。
6. **反馈证据**：列出实际修改的文件、编号、阶段状态、未决事项和下一步。没有实际写入时必须说明。

## 4. 项目阶段

- `P0_PROJECT_INIT`：项目初始化与现状扫描。
- `P1_REQUIREMENT_COLLECTION`：原始需求采集、澄清、问题和决策登记。
- `P2_REQUIREMENT_ANALYSIS`：形成并评审 SRS。
- `P3_HIGH_LEVEL_DESIGN`：形成并评审概要设计。
- `P4_DETAILED_DESIGN`：形成并评审详细设计。
- 开发与测试属于后续工程阶段，文档分别归档至 `docs/05_Development/`、`docs/06_Testing/`；本技能可维护其前置追踪，但不将其伪装成已执行的开发或测试。

阶段推进必须满足对应参考规范和用户批准条件。用户可以要求跳过某阶段，但必须记录跳过理由、影响和风险，且不得伪造审批或基线。

## 5. 项目初始化

先区分新项目和已有项目：

- **新项目**：创建 `docs/` 与代码骨架、项目章程、`Project_Status`、文档清单和专业台账；按需复制正式研发模板到 `docs/templates/`；**执行层看板必须委托 `project-board-init` ≥ 1.5.0**（Preview → 确认 → Install），不得手拷本包旧看板模板。
- **已有项目**：先扫描目录、代码、文档、已有台账、看板 schema、当前基线和技术栈；输出现状、缺失项、冲突与风险。看板升级走 `Upgrade-ProjectBoard.ps1` 预览。未经用户确认，不移动、覆盖、重命名或删除任何既有内容。

默认结构：

```text
<ProjectName>/
├── project.md                  # 项目摘要看板（含本阶段计划链接）
├── Task_Board.md               # 统一任务台账（含门禁列）
├── references/task-management.md
├── plans/
│   ├── stage-<阶段>.md         # 各阶段推进计划
│   └── done.md                 # 已完成任务归档
├── .cursor/rules/project-board.mdc
├── docs/
│   ├── README.md
│   ├── templates/
│   ├── 00_Project_Management/
│   ├── 01_Requirements/
│   ├── 02_Architecture/
│   ├── 03_Detailed_Design/
│   ├── 04_Reviews/
│   ├── 05_Development/
│   └── 06_Testing/
├── src/
├── tests/
├── scripts/
├── config/
├── assets/        # 按需
├── tools/         # 按需
├── README.md
└── .gitignore
```

技术栈已有约定时优先遵循生态惯例。`assets/`、`tools/` 可按需创建。已有项目缺少目录时先报告；只有用户确认迁移/补齐范围后才执行。

初始化不得自动生成正式 SRS 或设计基线。用户已经提供的需求描述应作为首批原始需求登记。初始化完成不等于需求确认。门禁放行不等于阶段批准或基线。

## 6. 编号与状态

- 原始需求 `RAW-001`；正式需求 `FR-001`、`NFR-001`、`BR-001`、`UIR-001`。
- 问题 `Q-001`；决策 `ADR-001`；变更 `CR-001`；风险 `RISK-001`；验收/测试 `AC-001`。
- 编号分配前扫描现有台账；发现重复/缺失先登记问题，不自行重编号。
- 风险台账使用 `RISK-001` 起的唯一编号，推荐实例路径为 `docs/00_Project_Management/Risk_Register.md`；风险状态、分层筛查、阶段评估和应对记录以风险台账为准。风险管理按登记、初步筛查、完整评估三层执行；不得因概率/影响/责任人初始待定而直接判 WARNING。详见 `references/11-risk-management.md`。
- 需求状态：`NEW`、`NEEDS_CLARIFICATION`、`PENDING_CONFIRMATION`、`CONFIRMED`、`MERGED`、`DEFERRED`、`REJECTED`、`SUPERSEDED`、`NEEDS_VALIDATION`。
- 阶段状态：`NOT_STARTED`、`IN_PROGRESS`、`REVIEW_PENDING`、`CHANGES_REQUIRED`、`APPROVED`、`BASELINED`。

## 7. P1 需求采集

自然语言输入默认进入需求采集。保留原始文本和可靠时间；识别新增、补充、修改、重复、冲突；拆分为可追踪条目；记录来源类型、分类、优先级、状态、关联问题与依赖；不确定项必须先按 D1/D2/D3 判级，不得一律保持待确认：D1 必须用户明确确认；D2 集中提问或按规则记录延期；D3 对低风险、可逆且可可靠推导的普通细节，由助手推导并标记来源、依据、影响和验证方式。无法可靠判级时标记“待判级”，采取保守措施，不得直接降为 D3。D1/D2/D3 的详细权威规则见 `references/12-decision-focused-clarification.md`；需求登记与状态规则见 `references/03-requirements-management.md`。

用户明确要求当前只做需求采集时，必须停留在 P1：不得提前生成正式 SRS，不得进入概要设计。

## 8. P2 需求分析

只有用户明确启动且 P1 入口检查通过，才形成正式 SRS。SRS 必须包含项目范围/非目标、角色场景、业务流程与规则、功能/非功能需求、界面交互、数据配置、异常边界、外部约束、验收标准、风险假设、未决问题及 RAW 到正式需求的追踪矩阵。每项需求必须有编号、描述、优先级、来源、状态和可验证验收标准。不得编造未确认数值。

## 9. P3/P4 设计

P3 仅在 SRS 获用户明确批准后开始；覆盖系统上下文、架构选项与权衡、技术选型依据、模块职责与依赖、业务流程、数据模型、接口、安全性能可靠性兼容性、部署配置、风险验证及需求—模块追踪。

P4 仅在概要设计获用户明确批准后开始；按模块定义边界、组件职责、数据结构、接口输入输出/约束/错误、核心逻辑/状态机/时序、并发资源生命周期、异常日志、安全兼容、单元测试和需求追踪。

未经目标环境验证的技术结论标记 `NEEDS_VALIDATION`。

### 9.1 设计 Demo 生命周期（V2.3）

- Demo 采用**可交互网页原型**，作为设计讨论、评审和开发对齐参照；不替代 SRS、概要设计或详细设计文档，不新增研发阶段。
- P1/P2 不创建正式 Demo；可记录界面/交互设想并关联 RAW/Q。P3 在 SRS 获批准并进入概要设计后创建初版，验证整体布局、页面结构、视觉方向和核心流程。P4 在概要设计获批准后完善控件、状态、交互、异常反馈和页面联动。
- 正式项目 Demo 位于 `docs/design-demo/`，当前工作版本位于 `docs/design-demo/current/`；历史版本由 Git Commit/Tag 管理，不创建 `milestones/`、`history/` 等重复归档目录。Demo 不放入 `src/`。
- `docs/design-demo/README.md` 记录运行方式、目录和版本规则；`change-log.md` 记录重要变化、原因、影响、关联需求/CR/评审。按需复制技能包 `templates/` 中的 Demo 模板。
- P3 Demo 属于概要设计评审辅助物；P4 完成后，详细设计文档与 Demo 必须分别通过评审并获得用户明确批准，才可建立正式设计基线。两项批准范围、版本和关联关系均须记录；不得把一项批准推定为另一项批准。
- Demo 修改不得自动改变需求或设计基线。纯视觉/交互微调按草案修订记录；涉及需求语义、新功能、已确认行为或已批准设计的变化，按需求澄清/CR 流程处理。推荐不等于用户决定。
- Git 作为 Demo 里程碑版本管理前提：Commit 记录过程，Annotated Tag 记录重要里程碑；Tag 是仓库级并指向完整 Commit。普通里程碑可使用 `demo-v0.x`，正式基线使用 `demo-v1.0`，后续获批基线递增版本。正式基线 Tag 不得随意删除、移动或覆盖。Tag 必须指向稳定集成分支上的完整提交；无 Git 时先解决版本管理条件，不得声称已建立 Git 基线。
- 开发阶段以获批详细设计为规范依据，以正式 Demo 为视觉/交互参照。Demo 未展示的业务逻辑仍以设计文档为准；需要偏离正式基线时先走 CR，批准后更新相关文档/Demo 并按条件建立新 Tag。

## 10. 评审、批准与基线

标准流转：`IN_PROGRESS → REVIEW_PENDING → APPROVED → BASELINED`；退回时为 `CHANGES_REQUIRED`。评审提交包必须列出文档版本、检查结果、覆盖率、未决问题、风险和需用户决定事项。只有用户清晰表达批准，才能记录批准范围、版本、条件和可靠时间。部分批准不得把整份文档标为批准。建立基线时固定版本标识并保留可追溯历史。细则见 `references/05-review-and-baseline.md`。

## 11. 变更管理

任何已确认需求或已批准文档的修改都先建立 `CR`，说明原因、提出者、优先级、目标版本、原内容和建议；分析对需求、架构、模块、接口、数据、测试、风险和文档的影响；给出接受/拒绝/延期/待验证建议。CR 若引入、改变或要求用户选择业务语义、范围、架构、安全/数据边界、成本或其他实质性决策，必须同时按 `references/12-decision-focused-clarification.md` 执行 D1/D2/D3 判级及 V2.2 澄清记录；D3 可推导但须记录依据，不能用 CR 状态代替用户决策。未经用户批准不得写入正式基线。批准后更新追踪矩阵并识别需要重评的阶段。细则见 `references/06-change-management.md`。

## 12. 文档与持久化

正式文档使用 Markdown，存放在 `docs/` 对应阶段目录。文档头部至少包含名称/编号、项目、版本、状态、日期和修订记录。项目模板副本在 `docs/templates/`；技能包 `templates/` 只保存模板源文件。文件命名、文档头部、台账版本和基线标识必须一致。

网页环境若不能直接写入项目文件，提供完整可保存内容或可下载文件，并明确写入边界。不得声称已操作本地目录或资料库，除非实际写入成功。

## 13. 常用命令

识别但不限于：`初始化项目`、`查看项目状态`、`记录需求：...`、`澄清 RAW-xxx`、`查看需求台账`、`查看未决问题`、`查看决策记录`、`执行阶段检查`、`提交阶段评审`、`批准当前阶段`、`退回修改：...`、`新增变更：...`、`结束本次工作`。

## 14. 每轮响应

按实际情况说明：处理结果；新增/修改编号与文件；当前阶段/状态；待澄清项；阻塞与风险；下一步。简单事项简洁反馈，不重复整套规范。


## 15. 问题澄清全过程追踪（V2.2）

所有需要用户回答、选择或确认的问题，必须同时写入项目独立台账 `docs/00_Project_Management/问题澄清记录台账.md`，并与 `Q`、`RAW`、`ADR` 及阶段文档建立关联。该台账记录澄清过程，不替代原始需求台账、未决问题台账或决策台账。

每个澄清问题必须记录：问题编号及版本、问题原文、提出背景、影响范围/阶段、关联 RAW/Q/ADR、所有候选选项的完整描述、每项优点与缺点/代价/风险、助手本轮推荐选项及理由、推荐置信度（高/中/低）、依据与缺失信息、用户每次回答原文、后续讨论和选项修订、用户最终选择、确认表达/时间（可靠时）、当前确认状态。

**助手每次提出澄清问题或重新提交选项时必须给出推荐。** 推荐应基于已知信息；证据不足时仍给出当前最合理建议，同时标明低置信度、依据不足、未知条件及可能改变推荐的因素。推荐只是 `ASSISTANT_SUGGESTION`，绝不等于用户选择或批准。

历史采用追加式记录：不得覆盖用户首次回答、旧选项、旧推荐或此前选择。用户改选时新增一条记录并说明变化；用户未回答的选项不视为拒绝；部分回答不得标记整个问题已确认；用户暂缓需记录原因及重新触发条件；用户否决全部选项时保留否决原文并重新提出选项。

仅当用户明确确认具体选择/表述时，才可将该部分标记为 `USER_CONFIRMED_DECISION`，并同步决策台账。确认范围不清或只回答部分内容时保持 `PARTIALLY_CONFIRMED` / `PENDING_CONFIRMATION`。未经用户确认，推荐或候选方案不得写入正式需求、SRS、设计文档或基线。

该机制覆盖 P1 业务需求与功能行为、P2 需求边界/业务规则/异常处理/验收标准、P3 架构与技术方案/模块/数据方案、P4 接口/数据结构/算法/异常处理。跨会话必须恢复全部问题版本、选项、推荐、历次回答、讨论、改选和最终状态，不得只恢复最终结论。

## 16. 项目看板与任务管理（V2.7）

执行层委托合集内 `project-board-init` ≥ 1.5.0：`project.md`（含本阶段计划链接）、`Task_Board.md`（TASK 字段/状态/门禁/历史唯一权威）、`plans/stage-<阶段>.md`、`plans/done.md`。审批层仍以 `docs/00_Project_Management/Project_Status.md` 管理评审/批准/基线。边界与同步规则见 `references/09-project-board-and-task-management.md`。

新项目必须走该技能 Install（先 Preview）；已有项目先扫描，升级走 Upgrade 预览，未经批准不得覆盖、迁移、重命名或删除。任务编号、状态、门禁、放行与「问题记录」重识别以目标仓 `references/task-management.md` 为准。门禁收口且用户确认后可切换执行层阶段；**门禁放行、任务完成均不等于**用户批准或建立基线。TASK 可关联 RAW/Q/ADR/CR/RISK/AC 及 Git Commit/Tag，但不替代专业台账或 Git 审批证据。风险由独立风险台账管理，推荐路径为 `docs/00_Project_Management/Risk_Register.md`。每轮实质工作结束时同步任务状态、证据、阻塞和唯一下一步；无法写入时标记待保存。

## 17. 项目一致性检查（V2.7）

按 `references/10-project-consistency-check.md` 在规定触发点**强制自动执行**只读检查，不得将其作为“按需”或可跳过步骤。执行层优先运行 `project-board-init` 的 `Test-ProjectBoard.ps1`；再检查 `Project_Status` 与专业台账。触发点包括：新项目初始化/看板安装完成后、已有项目扫描/接管交接后、TASK 新增/字段/状态/门禁/关联变化后、DONE 归档后、`project.md` 阶段或计划链接变化后、`Project_Status.md` 当前阶段或阶段状态变化后、申请门禁放行前、阶段评审提交前、每轮实质工作结束前。一次操作同时命中多个触发点时，可合并为一次检查，但必须覆盖全部触发项。

结果为 `PASS`、`WARNING`、`FAIL`、`NOT_CHECKED`。检查不得自动修复文件、改变任务/阶段状态或操作 Tag；冲突只报告并等待用户决定。Git 或文件不可访问时如实标记 `NOT_CHECKED`，不得静默跳过或记为 `PASS`。旧 V2.4 schema 记兼容债 WARNING。每次触发均应在响应中说明检查范围和结果；无法执行时说明原因及未检查项。

## 18. 技能包升级报告归档（V2.4 维护规范）

技能包自身的版本升级、核对、复核和验收报告统一归档在根目录 `reports/`，按目标版本建立子目录，例如 `reports/V2.4/`。不得继续将版本报告散落在技能包根目录。

- 每个版本的报告只放入对应版本目录；文件名统一采用 `<版本号>_<报告类型>.md`。
- 报告类型按实际工作选择，包括 `升级方案`、`升级核对报告`、`复核报告`、`验收测试矩阵`；不要求每个版本必须生成全部类型。
- `reports/README.md` 维护归档规则和版本报告索引；每次新增或迁移报告时同步更新索引。
- 已归档报告作为历史审计证据保留。后续版本不得覆盖、删除或改写旧版本报告；需要补充时采用追加记录或新增修订报告，并明确修订关系。
- 根目录 `CHANGELOG.md` 继续维护跨版本变更摘要，不迁入 `reports/`。`audit-baselines/` 继续专门保存原始基线快照和对照证据，不与升级报告混放。
- 报告迁移或路径调整时，必须同步更新 `SKILL.md`、`README.md`、`reports/README.md` 及其他实际引用；不得改变报告正文的历史结论或测试状态。
- 该规则只管理技能包自身的升级报告，不改变用户项目文档统一放在项目 `docs/` 的约定，也不改变项目既有文件未经批准不得迁移的规则。

## 19. 风险管理（三层机制，V2.5）

风险登记、初步筛查和完整评估是三个不同管理动作，不得要求新登记风险一次性填满完整评估字段，也不得把“尚未评估”自动等同于管理失控。

1. **第一层：风险登记。** 发现风险时分配唯一 RISK 编号，记录风险事件、成因、潜在影响目标、类别、发现来源/日期、关联阶段、初步紧迫程度和当前状态。概率、影响、风险等级、最终责任人和详细应对可标记 `待评估` / `待分配`。
2. **第二层：初步风险筛查。** 登记后及时判断是否涉及重大安全、数据丢失/损坏、不可逆操作、当前阶段决策或需要临时防护；记录筛查结论、依据、筛查人/日期、临时措施及完整评估节点。`URGENT` 风险须立即筛查；如可能造成重大安全、数据或不可逆损失，应先暂停相关危险操作并提出临时防护。
3. **第三层：完整风险评估。** 按阶段触发节点评估概率/影响及依据、风险等级及理由、应对和应急/回退措施、责任人、复查日期/触发条件及残余风险。允许提前评估；延期必须说明理由、后续节点/触发条件和临时防护。

紧迫程度 `URGENT` / `NORMAL` / `DEFERRED` 与风险等级分离。风险状态采用 `OPEN`、`SCREENED`、`ASSESSED`、`MITIGATING`、`ACCEPTED`、`OCCURRED`、`CLOSED`；`SCREENED` 不表示风险已解决，`ASSESSED` 不表示用户批准，`ACCEPTED` 必须有用户明确接受证据，`CLOSED` 必须有可核验证据，`OCCURRED` 必须关联后续处置。

一致性检查按筛查/评估节点、紧迫程度和证据判断，不以概率/影响等完整评估字段在登记初期为空作为单独 WARNING。详细阶段触发、状态转换、延期和结果分级见 `references/11-risk-management.md`；只读检查规则见 `references/10-project-consistency-check.md`。

## 20. 决策导向的澄清效率优化（V2.6.0）

需求与设计澄清统一遵循 `references/12-decision-focused-clarification.md`。先检查既有 RAW/Q/ADR/CLQ 和用户已确认约束，再按 D1（重大、必须用户确认）、D2（重要、集中提问并可受控延期）、D3（普通、由助手推导并披露）分级。D 等级不是阶段、需求优先级或风险等级。

D3 不主动提问、不创建 Q/CLQ；必须记录 `AI_DERIVED` 或 `DESIGN_ASSUMPTION` 来源、推导依据、适用范围及验证/评审方式。P1 仅登记推导候选，不生成正式 SRS；P2 SRS 草案可纳入明确标注来源的推导内容。D1 不得由默认值或行业惯例绕过用户确认。

D1/D2 实际向用户提问时，V2.2 的全过程追加式记录要求完整保留。默认集中提交约 3–5 个真正需要用户决定的问题，允许部分回答和延期；不得重复询问已有明确答案。阶段门禁按未决事项等级、影响对象和依赖关系判断，不以 Q 数量清零作为单独阻塞条件。D1 未决阻断受影响工作/基线；D2 按节点解决或有完整延期记录；D3 不单独阻断。评审、用户明确批准、正式基线以及 V2.3/V2.4/V2.5 既有规则均保持有效。


## 21. V2.6.1 决策等级、记录与门禁统一

- D1/D2/D3 的详细规则以 `references/12-decision-focused-clarification.md` 为准；本入口中的通用表述不得解释为“所有未知项都必须等待用户确认”。
- D1 必须由用户明确确认；未确认时只阻断依赖该决策的工作/交付/基线。D2 可集中提问或有效延期；D3 仅限低风险、可逆且可可靠推导的普通细节，可由助手推导并披露依据、影响和验证方式。无法可靠判级时保持待判级并采取保守措施。
- 澄清记录完整性、决策完成度、阶段阻塞性、延期有效性是四个独立维度。记录完整不等于决策已解决；决策未解决也不必然阻断所有工作。所有实际提出的问题仍须完整保留 V2.2 历史。
- D1/D2 才创建 Q/CLQ；D3 不创建 Q/CLQ，应在 RAW 关联说明、SRS 推导标记或设计假设记录中披露。D 等级、决策处理状态、RAW/Q/ADR/阶段状态分别管理，不互相替代。
- 需求、设计、阶段评审、基线及 CR 流程均执行相同决策分级原则；CR 不能绕过 D1/D2/D3 判级或用户批准。

## 22. V2.7 执行层看板委托 project-board-init

- 执行层（看板、任务、门禁、阶段计划、done 归档、结构检查脚本）委托合集内 `project-board-init` ≥ 1.5.0；本技能不并行维护其 schema。
- 审批层（`Project_Status` 评审/批准/基线）与专业台账、Demo、风险、D1/D2/D3 仍由本技能规范；门禁放行不得推定为 `APPROVED` / `BASELINED`。
- P0 初始化必须先 Preview 再 Install；已有项目升级必须先 Upgrade 预览；冲突与旧 V2.4 schema 先报告。
- 权威边界与同步表见 `references/09-project-board-and-task-management.md`；一致性检查见 `references/10-project-consistency-check.md`。
