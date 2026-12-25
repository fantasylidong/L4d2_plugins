# [ANNE-SRV-10] Anne 进退服多语言播报与闲置刷屏屏蔽 (`anne_connect_announce`)

> **定位**：从 duoteserver.sp 拆出的轻量进退服提示、管理员上线欢迎、12 种断线原因本地化翻译与闲置刷屏抑制插件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-10` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_connect_announce`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `ANNE-SRV-05`、`ANNE-FIX-06` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-10-anne_connect_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-10-anne_connect_announce.zip) |
| **预编译二进制 (`anne_connect_announce.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_connect_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_connect_announce/anne_connect_announce.smx) |
| **插件源码 (`anne_connect_announce.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_connect_announce.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_connect_announce/anne_connect_announce.sp) |
| **多语言翻译 (`join.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`join.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/join.phrases.txt) |

## 核心功能与解耦设计说明

- **可读性极高的断线原因归类**：将晦涩的引擎英文 `player_disconnect` 原因（如连接超时、VAC 验证失败、地图缺失、客户端主动退出、被踢出等 12 类）转换为清晰的中文提示。
- **原生闲置提示降噪**：可拦截原版 `L4D_idle_spectator` 反复刷屏的闲置系统消息，保持公屏整洁。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-10-anne_connect_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-10-anne_connect_announce.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_connect_announce.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_connect_announce`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `anne_announce_connect` | ConVar（默认 `"1"`） | 是否播报玩家正在连接进服提示 (0/1) |
| `anne_announce_admin_join` | ConVar（默认 `"1"`） | 管理员通过 Steam 验证后是否播报进服提示 (0/1) |
| `anne_announce_disconnect` | ConVar（默认 `"1"`） | 是否拦截原版离服提示并按客户端语言翻译 12 种断线原因 (0/1) |
| `anne_suppress_idle_textmsg` | ConVar（默认 `"1"`） | 是否屏蔽系统自带的闲置聊天刷屏提示 L4D_idle_spectator (0/1) |
