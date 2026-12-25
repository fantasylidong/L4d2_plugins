# [ANNE-SRV-30] 竞技准备面板系统 (支持团队准备) (`readyup`)

> **定位**：Anne / Competitive Rework 10.3.1 模块化竞技准备面板系统，完整支持个人准备（1）、倒计时自动开局（2）与团队准备（3）三种模式。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-30` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/readyup`） |
| **当前版本** | `10.3.1` |
| **作者 / 来源** | CanadaRox, Target · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`、`builtinvotes` |
| **可选协同模块** | `ANNE-SRV-31`、`ANNE-SRV-32` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-30-readyup.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-30-readyup.zip) |
| **预编译二进制 (`readyup.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`readyup.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/readyup/readyup.smx) |
| **插件源码 (`readyup.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`readyup.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/readyup/readyup.sp) |
| **公共头文件 (`readyup.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`readyup.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/readyup.inc) |
| **多语言翻译 (`readyup.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`readyup.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/readyup.phrases.txt) |
| **配套公共翻译 (`pause.phrases.txt`)** | **必需同时放入** `addons/sourcemod/translations/`（`readyup/setup.inc` 启动时加载其中的 `Tag`/`PanelHide`/`PanelShow` 词条，完整 8 语种已随 `.zip` 一并打包） | [`pause.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/pause.phrases.txt) |

## 核心功能与解耦设计说明

- **模块化 10.3.1 超集架构**：采用 `readyup.sp` + 10 个职责清晰的 `readyup/*.inc` 子模块构建，完整囊括旧版团队准备（`ReadyMode_TeamReady`）与多语种 `readyup.phrases.txt` 翻译。
- **丰富的第三方页脚与状态挂钩**：对外暴露 `AddStringToReadyFooter`、`IsInReady`、`OnRoundIsLive` 等完整 Native 与 Forward，与 `ANNE-SRV-31 (pause)`、`ANNE-SRV-32 (specrates)` 及各类竞技插件无缝衔接。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-30-readyup.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-30-readyup.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `readyup.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并**务必同时下载 `readyup.phrases.txt` 与 `pause.phrases.txt`**（及所需语种如 `chi/` 子目录同名文件）放入 `left4dead2/addons/sourcemod/translations/`（即使未安装 `ANNE-SRV-31 pause`，本插件启动时亦需读取 `pause.phrases.txt` 中的面板显示/隐藏词条）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load readyup`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `l4d_ready_enabled` | ConVar（默认 `"1"`） | Enable this plugin. (Values: 0 = Disabled, 1 = Manual ready, 2 = Auto start, 3 = Team ready) |
| `l4d_ready_cfg_name` | ConVar（默认 `""`） | Configname to display on the ready-up panel |
| `l4d_ready_server_cvar` | ConVar（默认 `"sn_main_name"`） | ConVar to retrieve the server name for displaying on the ready-up panel |
| `l4d_ready_max_players` | ConVar（默认 `"12"`） | Maximum number of players to show on the ready-up panel. |
| `l4d_ready_disable_spawns` | ConVar（默认 `"0"`） | Prevent SI from having spawns during ready-up |
| `l4d_ready_survivor_freeze` | ConVar（默认 `"1"`） | Freeze the survivors during ready-up. When unfrozen they are unable to leave the saferoom but can move freely inside |
| `l4d_ready_enable_sound` | ConVar（默认 `"1"`） | Enable sounds played to clients |
| `l4d_ready_notify_sound` | ConVar（默认 `"buttons/button14.wav"`） | The sound that plays when a round goes on countdown |
| `l4d_ready_countdown_sound` | ConVar（默认 `"weapons/hegrenade/beep.wav"`） | The sound that plays when a round goes on countdown |
| `l4d_ready_live_sound` | ConVar（默认 `"ui/survival_medal.wav"`） | The sound that plays when a round goes live |
| `l4d_ready_autostart_sound` | ConVar（默认 `"ui/buttonrollover.wav"`） | The sound that plays when auto-start goes on countdown |
| `l4d_ready_chuckle` | ConVar（默认 `"0"`） | Enable random moustachio chuckle during countdown |
| `l4d_ready_secret` | ConVar（默认 `"1"`） | Play something good |
| `l4d_ready_delay` | ConVar（默认 `"3"`） | Number of seconds to count down before the round goes live. |
| `l4d_ready_force_extra` | ConVar（默认 `"2"`） | Number of seconds added to the duration of live count down. |
| `l4d_ready_autostart_delay` | ConVar（默认 `"5"`） | Number of seconds to count down before auto-start kicks in. |
| `l4d_ready_autostart_wait` | ConVar（默认 `"20"`） | Number of seconds to wait for connecting players before auto-start is forced. |
| `l4d_ready_autostart_min` | ConVar（默认 `"0.25"`） | Percent of max players (Versus = 8) in game to allow auto-start to proceed. |
| `l4d_ready_unbalanced_start` | ConVar（默认 `"0"`） | Allow game to go live when teams are not full. |
| `l4d_ready_unbalanced_min` | ConVar（默认 `"2"`） | Minimum of players in each team to allow a unbalanced start. |
| `l4d_ready_autoready` | ConVar（默认 `"0"`） | Automatically ready up a player after after <value> seconds if they are not afk (0 = disabled). |
| `l4d_ready_unready_limit` | ConVar（默认 `"0"`） | Maximum times a player can cancel a live countdown by unreadiness per round. 0 disables the limit. |
| `sm_ready` | 控制台/聊天指令 | Mark yourself as ready for the round to go live （聊天框 `!ready`） |
| `sm_r` | 控制台/聊天指令 | Mark yourself as ready for the round to go live （聊天框 `!r`） |
| `sm_toggleready` | 控制台/聊天指令 | Toggle your ready status （聊天框 `!toggleready`） |
| `sm_unready` | 控制台/聊天指令 | Mark yourself as not ready if you have set yourself as ready （聊天框 `!unready`） |
| `sm_nr` | 控制台/聊天指令 | Mark yourself as not ready if you have set yourself as ready （聊天框 `!nr`） |
| `sm_forcestart` | 管理员指令 | Forces the round to start regardless of player ready status. （聊天框 `!forcestart`） |
| `sm_fs` | 管理员指令 | Forces the round to start regardless of player ready status. （聊天框 `!fs`） |
| `sm_hide` | 控制台/聊天指令 | Hides the ready-up panel so other menus can be seen （聊天框 `!hide`） |
| `sm_show` | 控制台/聊天指令 | Shows a hidden ready-up panel （聊天框 `!show`） |
| `sm_return` | 控制台/聊天指令 | Return to a valid saferoom spawn if you get stuck during an unfrozen ready-up period （聊天框 `!return`） |
| `AddStringToReadyFooter` | Native 接口 | 供外部插件调用的公共 Native API |
| `EditFooterStringAtIndex` | Native 接口 | 供外部插件调用的公共 Native API |
| `FindIndexOfFooterString` | Native 接口 | 供外部插件调用的公共 Native API |
| `GetFooterStringAtIndex` | Native 接口 | 供外部插件调用的公共 Native API |
| `IsInReady` | Native 接口 | 供外部插件调用的公共 Native API |
| `IsReady` | Native 接口 | 供外部插件调用的公共 Native API |
| `ToggleReadyPanel` | Native 接口 | 供外部插件调用的公共 Native API |
