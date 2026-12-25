# [ANNE-SRV-07] Anne 安全屋角色互换与多优先级角色偏好 (`anne_survivor_char_pref`)

> **定位**：从 join.sp 独立拆出的生还者一代/二代 8 角色外观菜单（!c）、队友互换角色请求（!swapchar）与偏好持久化模块。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-07` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_survivor_char_pref`） |
| **当前版本** | `2.0.0` |
| **作者 / 来源** | 东, morzlee (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选协同模块** | `anne_db (ANNE-SRV-01)`、`anne_rpg (ANNE-STA-03)`、`survivor_identity_select (ANNE-GP-41)`、`ANNE-SRV-01`、`ANNE-SRV-05`、`ANNE-STA-03`、`ANNE-GP-41` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-07-anne_survivor_char_pref.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-07-anne_survivor_char_pref.zip) |
| **预编译二进制 (`anne_survivor_char_pref.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_survivor_char_pref.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_survivor_char_pref/anne_survivor_char_pref.smx) |
| **插件源码 (`anne_survivor_char_pref.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_survivor_char_pref.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_survivor_char_pref/anne_survivor_char_pref.sp) |
| **公共头文件 (`anne_survivor_pref.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`anne_survivor_pref.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_survivor_pref.inc) |
| **多语言翻译 (`join.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`join.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/join.phrases.txt) |
| **配置 / SQL 模板 (`survivor_preferences.sql`)** | 参考模板配置服务端或初始化表结构 | [`survivor_preferences.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/survivor_preferences.sql) |

## 核心功能与解耦设计说明

- **完整一代 + 二代 8 人生还者模型与手臂同步**：内置 `join_character_select.inc` 角色模型、第一人称手臂（Viewmodel Arms）与 `m_survivorCharacter` 净值映射，支持 `!c` 自由选人与 `!csc` 管理员指定角色。
- **智能双通道偏好持久化**：若服务器同时运行 `ANNE-STA-03 (anne_rpg)` 则直接委托其读写角色偏好；若未安装 RPG 但安装了 `ANNE-SRV-01 (anne_db)`，则自带带代数计数器重连保护的异步 SQL 持久化；两者均未安装时退化为纯当局内存选人。
- **自动避让全回合角色系统**：检测到 `All_round_survivor_identity_select`（`ANNE-GP-41`）在线时自动让出控制权，杜绝多选人插件冲突抢改模型。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-07-anne_survivor_char_pref.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-07-anne_survivor_char_pref.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_survivor_char_pref.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_survivor_char_pref`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `join_survivor_pref_db` | ConVar（默认 `"l4dstats"`） | 未加载 anne_rpg 时用于持久化角色偏好的 databases.cfg 配置名 |
| `join_survivor_models` | ConVar（默认 `"-1"`） | Admin models and optional bot models (-1 auto bot models outside matches, 0 disabled, 1 also allow auto bot models in matches) |
| `l4d_scs_botschange` | ConVar（默认 `"0"`） | Use the least represented model when a bot replaces another bot |
| `join_survivor_pref` | ConVar（默认 `"1"`） | Enable admin multi-priority survivor character preferences before leaving the safe area when PVE character selection is not active |
| `l4d_csm_admins_only` | ConVar（默认 `"1"`） | Legacy l4dscs.cfg option. Model menus always require admin access. |
| `l4d_scs_zoey` | ConVar（默认 `"1"`） | Legacy l4dscs.cfg option. Model changes preserve the survivor identity. |
| `l4d_scs_cookies` | ConVar（默认 `"0"`） | Legacy l4dscs.cfg option. Personal model selection is disabled. |
| `sm_swapchar` | 管理员指令 | Open the survivor character swap menu （聊天框 `!swapchar`） |
| `sm_c` | 控制台/聊天指令 | Open the admin survivor character/model/preference menu （聊天框 `!c`） |
| `sm_csc` | 管理员指令 | Select a survivor's model （聊天框 `!csc`） |
| `sm_cpref` | 管理员指令 | Configure admin survivor character preferences （聊天框 `!cpref`） |
