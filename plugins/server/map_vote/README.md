# [SRV-23] 战役与三方图原生投票换图 (`map_vote`)

> **定位**：基于原生投票库与引擎任务解析的官图/三方图双分类可视化投票换图插件（支持多语种战役名与章节名本地化）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `SRV-23` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/map_vote`） |
| **当前版本** | `0.9.5-custom` |
| **作者 / 来源** | fdxx, 东 (fantasylidong) · 深度定制增强 |
| **编译平台** | 跨平台 + GameData（`Linux / Windows` SMX 字节码与双端签名配置 \| `spcomp64 1.12.0.7263`） |
| **必需依赖** | `l4d2_nativevote + l4d2_source_keyvalues`（第三方前置插件）、`left4dhooks` |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`SRV-23-map_vote.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/SRV-23-map_vote.zip) |
| **预编译二进制 (`l4d2_map_vote.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_map_vote.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/map_vote/l4d2_map_vote.smx) |
| **插件源码 (`l4d2_map_vote.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`l4d2_map_vote.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/map_vote/l4d2_map_vote.sp) |
| **签名数据 (`l4d2_map_vote.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_map_vote.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_map_vote.txt) |
| **多语言翻译 (`chapters.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`chapters.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chapters.phrases.txt) |
| **多语言翻译 (`l4d2_map_vote.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`l4d2_map_vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_map_vote.phrases.txt) |
| **多语言翻译 (`missions.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`missions.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/missions.phrases.txt) |

## 核心功能与解耦设计说明

- **自动识别服务器已挂载 VPK 三方图**：直接通过 `l4d2_source_keyvalues` 读取引擎注册的所有官方战役与第三方地图章节，搭配 `missions.phrases.txt` 与 `chapters.phrases.txt` 呈现完整中文图名。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`SRV-23-map_vote.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/SRV-23-map_vote.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `l4d2_map_vote.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load l4d2_map_vote`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `l4d2_map_vote_version` | ConVar（默认 `"0.9.5-custom"`） | L4D2 Map vote plugin version. |
| `notify_map_next` | ConVar（默认 `"1"`） | 终局开始后提示投票下一张地图的方式. \n0=不提示, 1=聊天栏, 2=屏幕中央, 4=弹出菜单. |
| `l4d2_mapvote_autoreload` | ConVar（默认 `"2"`） | 输入 !mapvote 时是否自动刷新 VPK 与战役列表：0=关；1=仅管理员触发；2=所有人触发。 |
| `l4d2_mapvote_reload_cd` | ConVar（默认 `"10.0"`） | 自动刷新冷却（秒），避免被频繁触发导致卡顿。 |
| `l4d2_mapvote_versus_from_coop` | ConVar（默认 `"2"`） | 给缺少 versus 的战役临时注入 modes/versus：0=关，1=仅 Anne 派生 cfg，2=所有 cfg。 |
| `sm_v3` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!v3`） |
| `sm_maps` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!maps`） |
| `sm_chmap` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!chmap`） |
| `sm_mapvote` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!mapvote`） |
| `sm_votemap` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!votemap`） |
| `sm_mapnext` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!mapnext`） |
| `sm_votenext` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!votenext`） |
| `sm_reload_vpk` | 管理员指令 | 管理员指令 （聊天框 `!reload_vpk`） |
| `sm_update_vpk` | 管理员指令 | 管理员指令 （聊天框 `!update_vpk`） |
| `sm_missions_reload` | 管理员指令 | 管理员指令 （聊天框 `!missions_reload`） |
| `sm_missions_export` | 管理员指令 | 管理员指令 （聊天框 `!missions_export`） |
| `sm_mapvote_list` | 服务端指令 | List the actual third-party campaign menu for the current mode. |
