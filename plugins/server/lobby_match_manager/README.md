# [ANNE-SRV-29] Steam 大厅匹配与预留槽位管理 (`lobby_match_manager`)

> **定位**：基于 DHooks 与 SourceScramble 内存补丁的 Steam 大厅匹配预留锁精细管理器（支持手动/自动解绑大厅预留以突破 4/8 人直连限制）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-29` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/lobby_match_manager`） |
| **当前版本** | `0.15` |
| **作者 / 来源** | fdxx, Anne Team · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台 + GameData（`Linux / Windows` SMX 字节码与双端签名配置 \| `spcomp64 1.12.0.7263`） |
| **必需依赖** | `ANNE-SRV-24`、`dhooks`、`sourcescramble` |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-29-lobby_match_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-29-lobby_match_manager.zip) |
| **预编译二进制 (`l4d2_lobby_match_manager.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_lobby_match_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/lobby_match_manager/l4d2_lobby_match_manager.smx) |
| **插件源码 (`l4d2_lobby_match_manager.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`l4d2_lobby_match_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/lobby_match_manager/l4d2_lobby_match_manager.sp) |
| **公共头文件 (`l4d2_lobby_match_manager_policy.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`l4d2_lobby_match_manager_policy.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_lobby_match_manager_policy.inc) |
| **签名数据 (`l4d2_lobby_match_manager.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_lobby_match_manager.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_lobby_match_manager.txt) |
| **多语言翻译 (`l4d2_lobby_match_manager.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`l4d2_lobby_match_manager.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_lobby_match_manager.phrases.txt) |

## 核心功能与解耦设计说明

- **解决多人服大厅锁槽痛点**：精准控制 SRCDS 的 Steam Lobby Reservation Cookie，支持在玩家从匹配大厅进服后自动或按指令（`sm_lobby_unreserve`）清理大厅预留，使第 5+ 名玩家顺畅直连进服而不报 `Server is full / reserved`。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-29-lobby_match_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-29-lobby_match_manager.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `l4d2_lobby_match_manager.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load l4d2_lobby_match_manager`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `l4d2_lobby_match_manager_version` | ConVar（默认 `"0.15"`） | version |
| `l4d2_lmm_unreserve_type` | ConVar（默认 `"0"`） | Direct joins never create reservations. 0=Keep pre-existing reservation, 1=Anne mode: keep pre-existing reservation until the third player joins, 2=Unreserve when lobby full, 3=Clear stale reservation while empty. |
| `l4d2_lmm_reservation_modify_flags` | ConVar（默认 `"7"`） | Modify the lobby settings applied by the client to the server.\nSee RMFLAG_* (need cvar l4d2_lmm_unreserve_type != 1). |
| `sm_lobby_status` | 管理员指令 | 管理员指令 （聊天框 `!lobby_status`） |
| `sm_lobby_set` | 管理员指令 | 管理员指令 （聊天框 `!lobby_set`） |
| `sm_lobby_unreserve` | 服务端指令 | Remove the lobby reservation so more players can join. |
