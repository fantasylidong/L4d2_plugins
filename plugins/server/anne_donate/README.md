# [ANNE-SRV-09] Anne 游戏内赞助菜单与完单校验 (`anne_donate`)

> **定位**：从 join.sp 剥离的独立赞助展示页（!donate）、通关结算页（!finish）与服务器厕所暂离休息提示（!wc / !wccancel）模块。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-09` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_donate`） |
| **当前版本** | `2.0.0` |
| **作者 / 来源** | 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `SteamWorks (用于 HTTP POST 完单同步)` |
| **可选协同模块** | `ANNE-SRV-05`、`ANNE-SRV-08` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-09-anne_donate.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-09-anne_donate.zip) |
| **预编译二进制 (`anne_donate.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_donate.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_donate/anne_donate.smx) |
| **插件源码 (`anne_donate.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_donate.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_donate/anne_donate.sp) |
| **多语言翻译 (`join.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`join.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/join.phrases.txt) |
| **配置 / SQL 模板 (`anne_donate.cfg.example`)** | 参考模板配置服务端或初始化表结构 | [`anne_donate.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/anne_donate.cfg.example) |

## 核心功能与解耦设计说明

- **单一职责社区互动小工具**：将原本混杂在换队逻辑中的 `!donate`、`!finish` 网页跳转以及趣味 `!wc` 暂离播报拆为独立可选插件，不开启社区网页功能的纯净服可直接不装。
- **全参数脱敏配置**：默认 URL 均为空字符串，配合 `configs/sourcemod/anne_donate.cfg.example` 模板按需填写自有社区页面。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-09-anne_donate.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-09-anne_donate.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_donate.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_donate`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sm_donate_url` | ConVar（默认 `""`） | 赞助下单与完单校验接口 URL（默认留空关闭，需服主自行配置后端地址） |
| `sm_donate_title` | ConVar（默认 `"Server Sponsor"`） | 赞助 MOTD 面板标题 |
| `sm_donate_language_redirect` | ConVar（默认 `"1"`） | 是否根据客户端语言向赞助 URL 追加 lang 参数 |
| `sm_donate` | 控制台/聊天指令 | Open sponsor tier menu （聊天框 `!donate`） |
| `sm_wc` | 控制台/聊天指令 | Confirm sponsor payment with email （聊天框 `!wc`） |
| `sm_wanchen` | 控制台/聊天指令 | Confirm sponsor payment with email （聊天框 `!wanchen`） |
| `sm_finish` | 控制台/聊天指令 | Confirm sponsor payment with email （聊天框 `!finish`） |
| `sm_wccancel` | 控制台/聊天指令 | Cancel pending sponsor reminder （聊天框 `!wccancel`） |
| `sm_donate_reload` | 管理员指令 | Reload configs/anne_donate.cfg （聊天框 `!donate_reload`） |
