# [ANNE-SRV-06] Anne Steam 延迟验证守卫与共享账号拦截 (`anne_steam_auth_guard`)

> **定位**：从 join.sp 独立拆出的 Steam 延迟验票旁观锁定、未认证禁言禁麦指令拦截与可选家庭共享账号拦截守卫。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-06` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_steam_auth_guard`） |
| **当前版本** | `2.0.0` |
| **作者 / 来源** | 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选协同模块** | `SteamWorks (家庭共享检测与 Steam 离线免踢保护)`、`basecomm / sourcecomms`、`ANNE-SRV-05`、`ANNE-FIX-06` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-06-anne_steam_auth_guard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-06-anne_steam_auth_guard.zip) |
| **预编译二进制 (`anne_steam_auth_guard.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_steam_auth_guard.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_steam_auth_guard/anne_steam_auth_guard.smx) |
| **插件源码 (`anne_steam_auth_guard.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_steam_auth_guard.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_steam_auth_guard/anne_steam_auth_guard.sp) |
| **多语言翻译 (`join.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`join.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/join.phrases.txt) |

## 核心功能与解耦设计说明

- **防假死票与幽灵号破坏**：针对 Steam 后端波动导致的延迟验票（连接后迟迟未触发 `OnClientPostAdminCheck` / `GetClientAuthId`），将未验票客户端安全锁定在旁观席，拦截换队、刷屏聊天、语音与敏感指令，超时未通过验票自动踢出。
- **可选 SteamWorks 家庭共享检测**：若服务器安装了 `SteamWorks` 扩展并开启开关，可识别借用家庭共享游戏库的小号并自定义放行或踢出策略。
- **对外暴露 `AnneSteamAuth_IsClientBlocked` Native**：供 `ANNE-SRV-05 (anne_join_team)` 等插件零耦合查询客户端当前是否处于验票冻结期。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-06-anne_steam_auth_guard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-06-anne_steam_auth_guard.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_steam_auth_guard.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_steam_auth_guard`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `join_require_steam_auth` | ConVar（默认 `"1"`） | SteamID 通过 Steam 验证前禁止加入生还者或特感队伍（只能旁观） |
| `join_steam_auth_timeout` | ConVar（默认 `"180"`） | 进入游戏后多少秒仍未通过 Steam 验证则踢出重连（0 = 只拦截不踢；服务器自身与 Steam 断联时不踢） |
| `join_steam_auth_block_commands` | ConVar（默认 `"1"`） | SteamID 通过验证前禁止除旁观和引擎必需命令外的所有指令 |
| `join_steam_auth_block_chat` | ConVar（默认 `"1"`） | SteamID 通过验证前禁止普通聊天 |
| `join_steam_auth_block_voice` | ConVar（默认 `"1"`） | SteamID 通过验证前临时禁用语音发言 |
| `join_enable_kickfamilyaccount` | ConVar（默认 `"0"`） | 是否踢出 Steam 家庭共享账户（需安装 SteamWorks 扩展，默认 0 关闭） |
| `AnneSteamAuth_IsClientBlocked` | Native 接口 | 供外部插件调用的公共 Native API |
