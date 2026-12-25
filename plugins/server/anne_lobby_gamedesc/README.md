# [ANNE-SRV-16] Anne 大厅预约自动解绑、席位与游戏描述 (`anne_lobby_gamedesc`)

> **定位**：从 duoteserver.sp 拆出并重构的事件驱动型 !slots 席位查询、满员大厅自动解绑与 SteamWorks 游戏描述标签设置插件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-16` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_lobby_gamedesc`） |
| **当前版本** | `1.2.0` |
| **作者 / 来源** | 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `left4dhooks (dhooks, 用于 L4D_LobbyUnreserve)`、`SteamWorks (用于自定义游戏描述)`、`ANNE-SRV-15`、`ANNE-SRV-23`、`ANNE-SRV-29` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-16-anne_lobby_gamedesc.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-16-anne_lobby_gamedesc.zip) |
| **预编译二进制 (`anne_lobby_gamedesc.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_lobby_gamedesc.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_lobby_gamedesc/anne_lobby_gamedesc.smx) |
| **插件源码 (`anne_lobby_gamedesc.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_lobby_gamedesc.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_lobby_gamedesc/anne_lobby_gamedesc.sp) |

## 核心功能与解耦设计说明

- **剔除 100Hz OnGameFrame 滥用**：旧版每帧调用 `SteamWorks_SetGameDescription` 造成无谓开销；本插件改为在配置加载、Steam 主服连接成功及参数变更时事件触发更新，并在在线人数达到阈值时自动解除 Steam 大厅预留锁以放行直连玩家。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-16-anne_lobby_gamedesc.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-16-anne_lobby_gamedesc.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_lobby_gamedesc.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_lobby_gamedesc`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `anne_gamedesc_override` | ConVar（默认 `""`） | 自定义 Steam 服务器浏览器游戏描述文本（留空则保持原版 L4D2 描述；事件驱动设置，零每帧开销） |
| `anne_lobby_unreserve_humans` | ConVar（默认 `"5"`） | 当在服真人数量达到该值时自动解除大厅预约并关闭 sv_allow_lobby_connect_only（0 = 关闭自动解绑） |
| `anne_slots_max` | ConVar（默认 `"0"`） | 切图/过关时自动应用的 sv_maxplayers 席位数（0 = 不主动覆盖） |
| `anne_disable_sbfix_when_full` | ConVar（默认 `"0"`） | 真人数量达到 survivor_limit 时是否自动关闭 sb_fix_enabled (0/1) |
| `sm_slots` | 管理员指令 | Set server max player slots (sm_slots <1-32>) and unreserve lobby if > 4 （聊天框 `!slots`） |
