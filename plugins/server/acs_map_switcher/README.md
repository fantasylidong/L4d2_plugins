# [ANNE-SRV-27] ACS 自动战役轮换与切图套件 (`acs_map_switcher`)

> **定位**：完整的 Automatic Campaign Switcher (ACS v2.3.0) 自动战役轮换与终局提前投票套件（一次性打包 acs + l4d2_mission_manager + l4d2_changelevel 三件套及中英翻译）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-27` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/acs_map_switcher`） |
| **当前版本** | `2.3.0` |
| **作者 / 来源** | Chris Pringle, Target, Lux · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台 + GameData（`Linux / Windows` SMX 字节码与双端签名配置 \| `spcomp64 1.12.0.7263`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-27-acs_map_switcher.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-27-acs_map_switcher.zip) |
| **预编译二进制 (`acs.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`acs.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/acs.smx) |
| **插件源码 (`acs.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`acs.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/acs.sp) |
| **预编译二进制 (`l4d2_mission_manager.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_mission_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/l4d2_mission_manager.smx) |
| **插件源码 (`l4d2_mission_manager.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`l4d2_mission_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/l4d2_mission_manager.sp) |
| **预编译二进制 (`l4d2_changelevel.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_changelevel.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/l4d2_changelevel.smx) |
| **插件源码 (`l4d2_changelevel.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`l4d2_changelevel.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/l4d2_changelevel.sp) |
| **公共头文件 (`l4d2_mission_manager.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`l4d2_mission_manager.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_mission_manager.inc) |
| **签名数据 (`l4d2_changelevel.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_changelevel.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_changelevel.txt) |
| **多语言翻译 (`chapters.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`chapters.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chapters.phrases.txt) |
| **多语言翻译 (`missions.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`missions.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/missions.phrases.txt) |
| **配套资源 (`l4d2_mission_manager.gamedata.txt`)** | 安装至 `addons/sourcemod/gamedata/l4d2_mission_manager.txt` | [`l4d2_mission_manager.gamedata.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/l4d2_mission_manager.gamedata.txt) |
| **配套资源 (`acs.phrases.txt`)** | 安装至 `addons/sourcemod/translations/acs.phrases.txt` | [`acs.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/acs.phrases.txt) |
| **配套资源 (`acs.chi.phrases.txt`)** | 安装至 `addons/sourcemod/translations/chi/acs.phrases.txt` | [`acs.chi.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/acs_map_switcher/acs.chi.phrases.txt) |

## 核心功能与解耦设计说明

- **三合一完整抢救归档**：旧仓库仅零散存放了 `acs.sp`，缺少其运行必需的 `l4d2_mission_manager` 与安全切图底层 `l4d2_changelevel`；本条目将三款配套 `.smx`、跨平台 `CTerrorGameRules::IsMissionFinalMap` 签名以及完整中英文 `acs.phrases.txt` 一次性打包齐备。
- **终局关全民选图与平票决胜**：在救援关自动提醒玩家通过 `!mapvote` 预投下一场战役、通过 `!mapvotes` 查看实时得票榜，并在通关救援动画结束后自动无缝无黑屏切换至胜出地图。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-27-acs_map_switcher.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-27-acs_map_switcher.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `acs.smx`、`l4d2_mission_manager.smx`、`l4d2_changelevel.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load acs && sm plugins load l4d2_mission_manager && sm plugins load l4d2_changelevel`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `acs_version` | ConVar（默认 `"1.2.1"`） | Version of Automatic Campaign Switcher (ACS) on this server |
| `acs_voting_system_enabled` | ConVar（默认 `"1"`） | Enables players to vote for the next map or campaign [0 = DISABLED, 1 = ENABLED] |
| `acs_voting_sound_enabled` | ConVar（默认 `"1"`） | Determines if a sound plays when a new map is winning the vote [0 = DISABLED, 1 = ENABLED] |
| `acs_voting_ad_mode` | ConVar（默认 `"3"`） | Sets how to advertise voting at the start of the map [0 = DISABLED, 1 = HINT TEXT, 2 = CHAT TEXT, 3 = OPEN VOTE MENU]\n * Note: This is only displayed once during a finale or scavenge map * |
| `acs_voting_ad_delay_time` | ConVar（默认 `"10.0"`） | Time, in seconds, to wait after survivors leave the start area to advertise voting as defined in acs_voting_ad_mode\n * Note: If the server is up, changing this in the .cfg file takes two map changes before the change takes place * |
| `acs_next_map_menu_options` | ConVar（默认 `"0"`） | Controls the maps shown in the next map voting menu [0 = Official and addon maps(Default), 1 = Official maps only, 2 = Depending on the type of the current map ] |
| `acs_next_map_menu_excludes` | ConVar（默认 `"0"`） | Excludes certain map(s) from the map voting menu [0 = Nothing(Default), 1 = Current map ] |
| `acs_next_map_menu_order` | ConVar（默认 `"0"`） | Controls the order of maps shown in the next map voting menu [0 = Official then addon maps(Default), 1 = Random ] |
| `acs_next_map_ad_mode` | ConVar（默认 `"2"`） | Sets how the next campaign/map is advertised during a finale or scavenge map [0 = DISABLED, 1 = HINT TEXT, 2 = CHAT TEXT] |
| `acs_next_map_ad_interval` | ConVar（默认 `"60.0"`） | The time, in seconds, between advertisements for the next campaign/map on finales and scavenge maps |
| `acs_max_coop_finale_failures` | ConVar（默认 `"0"`） | The amount of times the survivors can fail a finale in Coop before it switches to the next campaign [0 = INFINITE FAILURES] |
| `acs_chmap_policy` | ConVar（默认 `"0"`） | Enable or disable \"!chmap\" and \"!chmap2\" commands\n 0 - Disabled (by default) \n 1 - Enabled, abstention is treated as NO \n 2 - Enabled, abstention is treated as YES. \n Option 2 can be used by trolls and griefers to force a map change as long as nobody else votes! |
| `acs_chmap_broadcast_interval` | ConVar（默认 `"180.0"`） | Controls the frequency of the \"!chmap\" advertisement, in second. |
| `acs_prevent_empty_server` | ConVar（默认 `"1"`） | If enabled, the server automatically switch to the first available official map when no one is playing a 3-rd map [0 = DISABLED, 1 = ENABLED] |
| `mapvote` | 控制台/聊天指令 | 控制台/聊天指令 |
| `mapvotes` | 控制台/聊天指令 | 控制台/聊天指令 |
| `sm_chmap` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!chmap`） |
| `sm_chmap2` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!chmap2`） |
| `sm_acs_maps` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!acs_maps`） |
| `sm_changelevel` | 管理员指令 | L4D2 changelevel method to release all resources （聊天框 `!changelevel`） |
| `sm_lmm_list` | 控制台/聊天指令 | Usage: sm_lmm_list [<coop\|versus\|scavenge\|survival\|invalid>] （聊天框 `!lmm_list`） |
| `L4D2_ChangeLevel` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_DecodeMapUniqueID` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_FindMapIndexByName` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_FindMissionIndexByName` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GamemodeToString` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetCurrentGameMode` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetInvalidMissionName` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetMapLocalizedName` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetMapName` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetMapUniqueID` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetMapUniqueIDCount` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetMissionLocalizedName` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetMissionName` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetNumberOfInvalidMissions` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetNumberOfMaps` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_GetNumberOfMissions` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_IsOnFinalMap` | Native 接口 | 供外部插件调用的公共 Native API |
| `LMM_StringToGamemode` | Native 接口 | 供外部插件调用的公共 Native API |
