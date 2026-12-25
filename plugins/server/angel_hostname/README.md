# [ANNE-SRV-18] Angel 风格服名与特感状态同步 (`angel_hostname`)

> **定位**：派蒙 AngelBeats 风格端口服名同步与 `[N特/M秒]` 标题后缀及 SteamWorks 游戏描述插件（已修复空指针、句柄泄漏与每帧调用问题）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-18` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/angel_hostname`） |
| **当前版本** | `2022.06.04-anne` |
| **作者 / 来源** | 我是派蒙啊, 东 · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `SteamWorks` |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-18-angel_hostname.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-18-angel_hostname.zip) |
| **预编译二进制 (`angel_hostname.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`angel_hostname.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/angel_hostname/angel_hostname.smx) |
| **插件源码 (`angel_hostname.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`angel_hostname.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/angel_hostname/angel_hostname.sp) |
| **配套资源 (`l4d2_hostname.txt.example`)** | 安装至 `addons/sourcemod/configs/hostname/l4d2_hostname.txt.example` | [`l4d2_hostname.txt.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/angel_hostname/l4d2_hostname.txt.example) |

## 核心功能与解耦设计说明

- **兼容性与稳定性增强**：在原版 `angel_hostname.sp` 基础上补齐了 `angel_infected_limit` 未加载时自动回退读取 `l4d_infected_limit` 的空指针保护、修复了 `KeyValues` 文件句柄未释放的内存泄漏，并将 `SteamWorks_SetGameDescription` 从 `OnGameFrame` 优化为连接与配置变更事件驱动。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-18-angel_hostname.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-18-angel_hostname.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `angel_hostname.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load angel_hostname`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `angel_game_description` | ConVar（默认 `"[Angel Beats!]"`） | SteamWorks 服务器列表游戏描述文本（留空则不覆盖） |
