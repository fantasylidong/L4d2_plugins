# [ANNE-SRV-28] 管理员菜单三方图与战役列表 (`adminmenu_mission_list`)

> **定位**：直接嵌入 SourceMod `!admin` 管理员菜单的官图与三方图分级换图列表插件，支持中文战役名与章节直达。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-28` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/adminmenu_mission_list`） |
| **当前版本** | `1.5.1` |
| **作者 / 来源** | fdxx, Anne Team · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-SRV-24`、`left4dhooks` |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-28-adminmenu_mission_list.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-28-adminmenu_mission_list.zip) |
| **预编译二进制 (`adminmenu_mission_list.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`adminmenu_mission_list.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/adminmenu_mission_list/adminmenu_mission_list.smx) |
| **插件源码 (`adminmenu_mission_list.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`adminmenu_mission_list.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/adminmenu_mission_list/adminmenu_mission_list.sp) |
| **多语言翻译 (`chapters.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`chapters.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chapters.phrases.txt) |
| **多语言翻译 (`l4d2_mm_adminmenu.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`l4d2_mm_adminmenu.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_mm_adminmenu.phrases.txt) |
| **多语言翻译 (`missions.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`missions.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/missions.phrases.txt) |

## 核心功能与解耦设计说明

- **零手工维护 maplist.txt**：自动枚举服务端当前挂载的所有官方战役与第三方 Addon 战役并注入 `!admin` 顶层换图菜单，管理员装新三方图后即装即见。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-28-adminmenu_mission_list.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-28-adminmenu_mission_list.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `adminmenu_mission_list.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load adminmenu_mission_list`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sm_vpk_reload` | 管理员指令 | Reloads VPKs and mission list. （聊天框 `!vpk_reload`） |
| `sm_adminmap_gentrans` | 管理员指令 | Force regenerates map translation files. （聊天框 `!adminmap_gentrans`） |
