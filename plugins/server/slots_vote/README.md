# [ANNE-SRV-23] 服务器席位上限投票调整 (`slots_vote`)

> **定位**：基于 BuiltinVotes 的房间最大玩家席位（sv_maxplayers）在线投票调整插件（!slots）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-23` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/slots_vote`） |
| **当前版本** | `1.1` |
| **作者 / 来源** | Spirit_12, Target · 社区经典精选 (Community Verbatim) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `builtinvotes` |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-23-slots_vote.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-23-slots_vote.zip) |
| **预编译二进制 (`slots_vote.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`slots_vote.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/slots_vote/slots_vote.smx) |
| **插件源码 (`slots_vote.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`slots_vote.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/slots_vote/slots_vote.sp) |
| **多语言翻译 (`slots_vote.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`slots_vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/slots_vote.phrases.txt) |

## 核心功能与解耦设计说明

- **玩家自助席位伸缩**：允许房内玩家在管理员设定的最小与最大席位区间内发起 BuiltinVotes 原生界面投票调整 `sv_maxplayers`，适合对抗或联机房限制旁观人数。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-23-slots_vote.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-23-slots_vote.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `slots_vote.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load slots_vote`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `slots_max_slots` | ConVar（默认 `"16"`） | Maximum amount of slots players can vote for. |
| `slots_nonAdmin_min_slots` | ConVar（默认 `"4"`） | Minimum amount of slots non-admin players can vote for. |
| `sm_slots` | 控制台/聊天指令 | 控制台/聊天指令 （聊天框 `!slots`） |
