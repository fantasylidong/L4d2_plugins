# [ANNE-SRV-31] 竞技安全暂停系统 (`pause`)

> **定位**：竞技与多特通用的安全战术暂停插件（!pause / !unpause / !ready / !forcepause），内置防暂停期间特感偷刷保护。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-31` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/pause`） |
| **当前版本** | `6.7` |
| **作者 / 来源** | CanadaRox, Sir, Forgetest, Target · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `builtinvotes` |
| **可选协同模块** | `ANNE-SRV-30` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-31-pause.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-31-pause.zip) |
| **预编译二进制 (`pause.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`pause.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/pause/pause.smx) |
| **插件源码 (`pause.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`pause.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/pause/pause.sp) |
| **公共头文件 (`pause.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`pause.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/pause.inc) |
| **多语言翻译 (`pause.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`pause.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/pause.phrases.txt) |

## 核心功能与解耦设计说明

- **防破暂停与防刷特偷跑**：接管引擎 `sv_pausable` 流程，支持战术暂停延迟（`sm_pausedelay`）、解暂停倒计时（`sm_unpausedelay`）、单局暂停次数限制（`sm_pauselimit`）、仅限管理员强暂模式（`sm_onlyforce`）以及双方队伍确认准备后面板同步解暂。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-31-pause.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-31-pause.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `pause.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load pause`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sm_onlyforce` | ConVar（默认 `"0"`） | Only allow for force pause and unpause functionality |
| `sm_pausedelay` | ConVar（默认 `"0"`） | Delay to apply before a pause happens. Could be used to prevent Tactical Pauses |
| `sm_unpausedelay` | ConVar（默认 `"3"`） | Delay to apply before an unpause happens. |
| `sm_initiatorready` | ConVar（默认 `"0"`） | Require or not the pause initiator should ready before unpausing the game |
| `sm_pauselimit` | ConVar（默认 `"0"`） | Limits the amount of pauses a player can do in a single game. Set to 0 to disable. |
| `sm_spectate` | 控制台/聊天指令 | Moves you to the spectator team （聊天框 `!spectate`） |
| `sm_spec` | 控制台/聊天指令 | Moves you to the spectator team （聊天框 `!spec`） |
| `sm_s` | 控制台/聊天指令 | Moves you to the spectator team （聊天框 `!s`） |
| `sm_pause` | 控制台/聊天指令 | Pauses the game （聊天框 `!pause`） |
| `sm_unpause` | 控制台/聊天指令 | Marks your team as ready for an unpause （聊天框 `!unpause`） |
| `sm_ready` | 控制台/聊天指令 | Marks your team as ready for an unpause （聊天框 `!ready`） |
| `sm_r` | 控制台/聊天指令 | Marks your team as ready for an unpause （聊天框 `!r`） |
| `sm_unready` | 控制台/聊天指令 | Marks your team as ready for an unpause （聊天框 `!unready`） |
| `sm_nr` | 控制台/聊天指令 | Marks your team as ready for an unpause （聊天框 `!nr`） |
| `sm_toggleready` | 控制台/聊天指令 | Toggles your team's ready status （聊天框 `!toggleready`） |
| `sm_forcepause` | 管理员指令 | Pauses the game and only allows admins to unpause （聊天框 `!forcepause`） |
| `sm_forceunpause` | 管理员指令 | Unpauses the game regardless of team ready status. Must be used to unpause admin pauses （聊天框 `!forceunpause`） |
| `sm_forcestart` | 管理员指令 | Unpauses the game regardless of team ready status. Must be used to unpause admin pauses （聊天框 `!forcestart`） |
| `sm_fs` | 管理员指令 | Unpauses the game regardless of team ready status. Must be used to unpause admin pauses （聊天框 `!fs`） |
| `sm_show` | 控制台/聊天指令 | Hides the pause panel so other menus can be seen （聊天框 `!show`） |
| `sm_hide` | 控制台/聊天指令 | Shows a hidden pause panel （聊天框 `!hide`） |
| `IsInPause` | Native 接口 | 供外部插件调用的公共 Native API |
