# [ANNE-SRV-26] 终局自动轮换与防炸服切图 (`map_changer`)

> **定位**：战役/对抗终局通关或团灭达标后的自动下一张官图/三方图轮换插件，防止救援结束后卡死或循环同一张地图。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-26` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/map_changer`） |
| **当前版本** | `1.0.5` |
| **作者 / 来源** | fdxx, Anne Team · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-SRV-24`、`left4dhooks` |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-26-map_changer.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-26-map_changer.zip) |
| **预编译二进制 (`map_changer.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`map_changer.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/map_changer/map_changer.smx) |
| **插件源码 (`map_changer.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`map_changer.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/map_changer/map_changer.sp) |
| **多语言翻译 (`map_changer.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`map_changer.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/map_changer.phrases.txt) |

## 核心功能与解耦设计说明

- **平滑接管终局切图流程**：支持自定义官图顺序轮换、三方图衔接以及终局通关后延迟安全切图，有效避免三方图未配置下一关导致的终局黑屏或崩服。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-26-map_changer.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-26-map_changer.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `map_changer.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load map_changer`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `map_changer_version` | ConVar（默认 `"1.0.5"`） | Map Changer plugin version. |
| `mapchanger_finale_change_type` | ConVar（默认 `"8"`） | 0 - 终局不换地图(返回大厅); 1 - 救援载具离开时; 2 - 终局获胜时; 4 - 统计屏幕出现时; 8 - 统计屏幕结束时 |
| `mapchanger_finale_failure_count` | ConVar（默认 `"3"`） | 终局团灭几次自动换到下一张图 |
| `mapchanger_finale_random_nextmap` | ConVar（默认 `"1"`） | 终局是否启用随机下一关地图 |
| `mapchanger_finale_failure_vote` | ConVar（默认 `"1"`） | 救援关第一回合是否投票决定启用终局团灭自动换图 |
| `mapchanger_finale_failure_vote_default` | ConVar（默认 `"1"`） | 投票关闭或无法发起时是否默认启用终局团灭自动换图 |
| `mapchanger_finale_failure_vote_delay` | ConVar（默认 `"30.0"`） | 救援关第一回合开始后延迟多少秒发起终局团灭自动换图投票 |
| `sm_setnext` | 管理员指令 | 设置下一张地图 （聊天框 `!setnext`） |
| `MC_SetNextMap` | Native 接口 | 供外部插件调用的公共 Native API |
