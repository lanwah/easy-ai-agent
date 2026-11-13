# CodeGraph：本机常用 `projectPath`

Agent 查有 `.codegraph/` 的仓时，`codegraph_explore` **必须**带下表或本机路径的**绝对路径**。其它仓用该仓根（或最近含 `.codegraph/` 的父目录）。

| 仓库 | `projectPath` |
|------|----------------|
| EverythingLabeled | `D:\Projects\Other\EverythingLabeled` |
| 移动护理 nis | `D:\Work\Git\NIS_SE\NIS_Gch_SE\React\nursing-nis-app` |
| 护理平台 plat | `D:\Work\Git\NIS_SE\NIS_Gch_SE\React\nursing-plat-app` |
| 护理平台 web | `D:\Work\Git\NIS_SE\NIS_Gch_SE\React\nursing-plat-web` |
| 打印助手 PrintAssistant | `D:\Work\Git\NIS_SE\NIS_Gch_SE\PC\Ewell.MCS.PrintAssistant` |

多机同步：改本文件并提交；或各机维护未提交的 `codegraph-project-path.local.mdc`（见仓库根 `codegraph-project-path.local.mdc.example`）。

## MCP（首次配置参考）

`~/.cursor/mcp.json` 中 CodeGraph 建议仅 `serve --mcp`，**不要** `--path` / `${workspaceFolder}`，以免省略 `projectPath` 时命中错误 default。改完后重启 CodeGraph MCP 或重载窗口。

```json
"args": ["serve", "--mcp"]
```
