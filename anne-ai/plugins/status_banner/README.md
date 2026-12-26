# [ANNE-AI-18] 纯净版服务器特感与难度状态面板 (`status_banner`)

> **定位**：从旧版 server.sp 净化的开局/进服特感参数横幅播报（!xx）与 ZonemodWeapon 武器规则联动插件（已彻底剔除每帧 OnGameFrame 轮询与隐蔽强拉刷特指令）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-18` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/status_banner`） |
| **当前版本** | `2.0.0` |
| **作者 / 来源** | Caibiii, 夜羽真白, 东 · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `confoglcompmod`（可选对抗框架）、[`ANNE-AI-01` (`infected_control`)](../infected_control/README.md)、[`ANNE-AI-15` (`dynamic_ai_difficulty`)](../dynamic_ai_difficulty/README.md)、[`SRV-15` (`lobby_gamedesc`)](../../../plugins/server/lobby_gamedesc/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-AI-18-status_banner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-18-status_banner.zip) |
| **预编译二进制 (`status_banner.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`status_banner.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/status_banner/status_banner.smx) |
| **插件源码 (`status_banner.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`status_banner.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/status_banner/status_banner.sp) |
| **公共头文件 (`anne_ai_version.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`anne_ai_version.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_ai_version.inc) |
| **多语言翻译 (`text.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`text.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/text.phrases.txt) |

## 核心功能与解耦设计说明

- **零每帧开销（Zero OnGameFrame）**：旧版 `server.sp` 曾在 `OnGameFrame` 中高频轮询状态并混入自杀与隐蔽 `sm_startspawn` 调试后门；本插件改为纯事件与 ConVar 变更驱动，仅负责 `!xx` 查询、回合开始/玩家进服时的当前特感数量/刷新间隔/武器配置横幅展示。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-AI-18-status_banner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-18-status_banner.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `status_banner.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load status_banner`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `ZonemodWeapon` | ConVar（默认 `"0"`） | 当前武器平衡档位标识 (0=Anne, 1=ZoneMod, 2=Anne+) |
| `anne_weapon_tier_exec_enable` | ConVar（默认 `"1"`） | ZonemodWeapon 变化时是否自动执行 vote/weapon/*.cfg 并拦截低特 Anne+ 档位 (0/1) |
| `AnnePluginVersion` | ConVar（默认 `"Latest"`） | 显示的 Anne 插件包版本标识 |
| `sm_xx` | 控制台/聊天指令 | Show current server SI, AI difficulty, and weapon status （聊天框 `!xx`） |
