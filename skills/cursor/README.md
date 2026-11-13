# Cursor 专有技能

本目录收录**仅适用于 Cursor** 的 Agent Skills（与平台无关或 Codex 侧技能放在 `skills/` 其它子目录）。

## 目录

| 技能 | 说明 |
|------|------|
| [load-user-cursor-rules](load-user-cursor-rules/) | 为项目启用中心化用户级 `.cursor/rules` 加载器 |

## 本机加载（junction）

推荐用目录联接指向合集内路径，例如：

```powershell
cmd /c mklink /J "$HOME\.agents\skills\load-user-cursor-rules" `
  "D:\Projects\AI\easy-ai-agent\skills\cursor\load-user-cursor-rules"
```

（将路径中的盘符与仓库根换成你本机实际位置。）

也可复制到 `%USERPROFILE%\.cursor\skills\<技能名>\`。新开 Agent 对话后即可命中。
