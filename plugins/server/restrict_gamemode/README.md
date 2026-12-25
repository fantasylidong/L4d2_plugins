# [ANNE-SRV-19] 游戏模式黑白名单与难度锁定 (`restrict_gamemode`)

> **定位**：防止玩家通过大厅带入错误模式（如战役服被带成对抗/清道夫）的游戏模式黑白名单拦截与战役难度锁定守护插件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-19` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/restrict_gamemode`） |
| **当前版本** | `1.3` |
| **作者 / 来源** | 东 · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-19-restrict_gamemode.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-19-restrict_gamemode.zip) |
| **预编译二进制 (`RestrictedGameModes.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`RestrictedGameModes.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/restrict_gamemode/RestrictedGameModes.smx) |
| **插件源码 (`RestrictedGameModes.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`RestrictedGameModes.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/restrict_gamemode/RestrictedGameModes.sp) |

## 核心功能与解耦设计说明

- **白名单 / 黑名单双模式防护**：支持检测 `mp_gamemode` 异常跳变，发现不允许的游戏模式时可选择自动切回默认模式（如 `coop`）或踢出大厅并重启房间，同时支持将 `z_difficulty` 强制锁定在专家（`Impossible`）等指定难度并记录审计日志。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-19-restrict_gamemode.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-19-restrict_gamemode.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `RestrictedGameModes.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load RestrictedGameModes`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `server_restricted_mode` | ConVar（默认 `"2"`） | 游戏模式限制插件使用模式 (0关闭插件, 1白名单模式, 2黑名单模式). |
| `server_allow_mode` | ConVar（默认 `"coop,realism,mutation4,community5"`） | 白名单模式. |
| `server_disallow_mode` | ConVar（默认 `"versus,scavenge,mutation2,mutation12,mutation13,mutation15,mutation18"`） | 黑名单模式. |
| `server_deal_with` | ConVar（默认 `"1"`） | 服务器碰到不允许模式的处理方式 (1更改为设置好的模式, 2踢出玩家并重启服务器). |
| `server_default_mode` | ConVar（默认 `"coop"`） | 默认模式和不允许模式切换为的模式. |
| `server_lock_difficult` | ConVar（默认 `"0"`） | 服务器是否锁定难度. |
| `server_default_difficult` | ConVar（默认 `"Impossible"`） | 服务器锁定难度. |
