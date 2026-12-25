# [ANNE-SRV-08] Anne 多语言网页 MOTD 与社区链接面板 (`anne_web_motd`)

> **定位**：从 join.sp 剥离并完成全面 URL 脱敏的多语言进服 MOTD 网页引导、!web 站点面板与 !ip 直连地址展示模块。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-08` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_web_motd`） |
| **当前版本** | `2.0.0` |
| **作者 / 来源** | 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `veterans_core (ANNE-STA-08)`、`ANNE-SRV-05`、`ANNE-STA-08` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-08-anne_web_motd.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-08-anne_web_motd.zip) |
| **预编译二进制 (`anne_web_motd.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_web_motd.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_web_motd/anne_web_motd.smx) |
| **插件源码 (`anne_web_motd.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_web_motd.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_web_motd/anne_web_motd.sp) |

## 核心功能与解耦设计说明

- **隐私脱敏与完全自定义**：所有默认网址参数均已置空（`""`），当服主未配置 URL 时自动静默跳过弹窗，绝不向任何第三方域名发起请求。
- **多语言 URL 分流与老兵免弹**：支持按客户端语言代码自动匹配中/英文 MOTD 页面，并可通过可选 `veterans` 库为熟客老玩家自动免除进服弹窗打扰。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-08-anne_web_motd.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-08-anne_web_motd.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_web_motd.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_web_motd`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sm_cfgmotd_title` | ConVar（默认 `"L4D2 Community Server"`） | MOTD 网页面板标题 |
| `sm_cfgmotd_url` | ConVar（默认 `""`） | 服务器社区主页 / 排行榜 URL（留空则关闭 !web 与默认 MOTD） |
| `sm_cfgmotd_language_redirect` | ConVar（默认 `"1"`） | 是否根据客户端语言自动追加 lang 参数或选用语言专属 URL |
| `sm_cfgmotd_url_en` | ConVar（默认 `""`） | 英语客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url |
| `sm_cfgmotd_url_chi` | ConVar（默认 `""`） | 简体中文客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url |
| `sm_cfgmotd_url_zho` | ConVar（默认 `""`） | 繁体中文客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url |
| `sm_cfgmotd_url_jp` | ConVar（默认 `""`） | 日语客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url |
| `sm_cfgmotd_url_ko` | ConVar（默认 `""`） | 韩语客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url |
| `sm_new_player_guide_url` | ConVar（默认 `""`） | 新玩家进服自动弹出的玩法指南 URL（留空则回退 sm_cfgmotd_url） |
| `sm_cfgip_url` | ConVar（默认 `""`） | 服务器列表 / IP 页面 URL（留空则关闭 !ip） |
| `sm_cfgmotd_join_popup` | ConVar（默认 `"1"`） | 玩家进服后是否自动弹出指南/MOTD 面板（需配置非空 URL） |
| `sm_web` | 控制台/聊天指令 | Open community web panel （聊天框 `!web`） |
| `sm_ip` | 控制台/聊天指令 | Open server IP list panel （聊天框 `!ip`） |
