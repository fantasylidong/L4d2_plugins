# [ANNE-GP-19] 开局全员回满实血与自动发包微插件 (`give_item_start`)

> 一句话定位：极简零依赖的战役开局补给微插件：每回合开始自动为全体生还者恢复 100 满实血、清空虚血并补发一个急救包。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-19` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/give_item_start`） |
| **当前版本** | `2022.11.08` |
| **作者 / 来源** | 东 (fantasylidong) · 旧仓原创单一职责解耦微插件（仅 57 行纯 SourceMod 标准库实现） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-18` 安全屋按人数动态发包](../saferoom_medkit_dynamic/README.md) · [`ANNE-SRV-12` 团灭重置与过关补给](../../server/anne_round_wipe_reset/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-19-give_item_start.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-19-give_item_start.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`giveitem.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/give_item_start/giveitem.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`giveitem.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/give_item_start/giveitem.sp) |

## 核心功能与解耦设计说明

- **极致轻量的单一职责范本**：曾内嵌于早期巨石 `server.sp` 中，现作为完全独立的 57 行微型插件保留——只做「每关开始回满 100 血 + 空槽补急救包」一件事。
- **零第三方扩展与零配置负担**：不依赖 `left4dhooks`、不依赖任何 GameData 或翻译文件，即插即用，适合快节奏爽服或训练服。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-19-give_item_start.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-19-give_item_start.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`giveitem.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/give_item_start/giveitem.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load giveitem` 即可生效。

## 核心参数与指令（ConVars & Commands）

> 本插件开箱即用，无需配置额外 ConVar 或控制台指令（按地图事件与游戏状态自动生效）。
