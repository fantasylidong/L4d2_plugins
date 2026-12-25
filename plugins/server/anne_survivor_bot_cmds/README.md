# [ANNE-SRV-11] Anne 多人 Bot 增删对齐与自杀指令 (`anne_survivor_bot_cmds`)

> **定位**：从 server.sp / duoteserver.sp 合并提炼的生还者 Bot 增删改工具（!addbot / !delbot / !setbot）与特感/生还自杀指令（!zs / !kill）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-11` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_survivor_bot_cmds`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | def075, Caibiii, 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选协同模块** | `l4d_CreateSurvivorBot (未安装时自动回退 sb_add)`、`ANNE-SRV-12`、`ANNE-SRV-13`、`ANNE-SRV-14` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-11-anne_survivor_bot_cmds.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-11-anne_survivor_bot_cmds.zip) |
| **预编译二进制 (`anne_survivor_bot_cmds.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_survivor_bot_cmds.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_survivor_bot_cmds/anne_survivor_bot_cmds.smx) |
| **插件源码 (`anne_survivor_bot_cmds.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_survivor_bot_cmds.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_survivor_bot_cmds/anne_survivor_bot_cmds.sp) |
| **多语言翻译 (`server.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`server.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/server.phrases.txt) |

## 核心功能与解耦设计说明

- **安全的 Bot 数量动态伸缩**：解锁 `survivor_limit` 原版 4 人硬上限约束，提供 `!addbot`、`!delbot`、`!setbot <数量>` 供多人生还服或管理员即时调整场上生还者人数。
- **防卡死自杀救援指令**：提供 `!zs` / `!kill`（支持配置是否仅限倒地/挂边/卡死或允许特感使用）以及管理员 `!killall` 清场指令，且完全不含任何刷特或团灭回血副作用。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-11-anne_survivor_bot_cmds.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-11-anne_survivor_bot_cmds.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_survivor_bot_cmds.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_survivor_bot_cmds`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `l4d_multislots_survivors_manager_enable` | ConVar（默认 `"0"`） | 是否启用生还者 Bot 数量动态对齐管理 (0/1) |
| `l4d_multislots_max_survivors` | ConVar（默认 `"4"`） | 生还者最大人数（仅自动踢多余 Bot，不踢真人，范围 4~16） |
| `anne_allow_survivor_suicide` | ConVar（默认 `"1"`） | 是否允许生还者使用 !zs / !kill 自杀 (0/1) |
| `sm_setbot` | 控制台/聊天指令 | Align survivor bot count to l4d_multislots_max_survivors （聊天框 `!setbot`） |
| `sm_addbot` | 管理员指令 | Add a survivor bot and increment survivor_limit （聊天框 `!addbot`） |
| `sm_delbot` | 管理员指令 | Remove an untaken survivor bot and decrement survivor_limit （聊天框 `!delbot`） |
| `sm_zs` | 控制台/聊天指令 | Commit suicide as survivor （聊天框 `!zs`） |
| `sm_kill` | 控制台/聊天指令 | Commit suicide as survivor （聊天框 `!kill`） |
| `sm_killall` | 管理员指令 | Slay all alive survivors （聊天框 `!killall`） |
