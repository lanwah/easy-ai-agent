# DEPRECATED — 请使用 project-board-init

自 software-predev-workflow **V2.7.0** 起，根目录 `project.md` **不再**由本模板实例化。

请使用合集内 `project-board-init`（≥ 1.5.0）安装：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "{project-board-init}/scripts/Install-ProjectBoard.ps1" -RepoRoot "<RepoRoot>" -Preview
```

权威模板：`skills/project-board-init/templates/project.md`  
规范：`skills/project-board-init/references/task-management.md`  
与本工作流的边界：`../references/09-project-board-and-task-management.md`
