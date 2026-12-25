# [ANNE-GP-15] 出门全图药丸路程分布提示 (`pill_hint`)

> 一句话定位：当生还者首次离开起点安全屋时，自动扫描全图沿途止痛药实体并按地图路程百分比（Flow %）汇总播报给生还者。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-15` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/pill_hint`） |
| **当前版本** | `1.0.4` |
| **作者 / 来源** | morzlee · Anne 原创自研机制插件（支持 Confogl 与纯战役 Nav 安全屋双重识别） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-14` 物资发光标记](../item_hint/README.md) · [`ANNE-GP-36` Boss 路程投票](../boss_vote/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-15-pill_hint.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-15-pill_hint.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_pill_hint.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/pill_hint/anne_pill_hint.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`anne_pill_hint.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/pill_hint/anne_pill_hint.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`anne_pill_hint.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/anne_pill_hint.phrases.txt) |

## 核心功能与解耦设计说明

- **一眼掌握当关补给分布**：在药役（AnneHappy / ZoneMod）或高难无包多特模式中，生还者一出门即可看到全图共有多少瓶药以及每处药丸位于百分之几的路程（如 `24%×2, 58%, 81%`），减少盲目搜房拖慢推进节奏。
- **智能剔除起点/终点安全屋但保留救援台补给**：自动区分普通章节安全屋与终局救援关（Finale），并防抖处理 `l4d2_door_lock` 传送 Bot 可能引发的重复出门事件。
- **零硬依赖软回退**：若加载了 `confoglcompmod` 则优先复用 `LGO_IsEntityInSaferoom`，在无 Confogl 的普通战役服自动回退至 `NAV_SPAWN_CHECKPOINT` 路网属性判定。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-15-pill_hint.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-15-pill_hint.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`anne_pill_hint.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/pill_hint/anne_pill_hint.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load anne_pill_hint` 即可生效。

## 核心参数与指令（ConVars & Commands）

> 本插件开箱即用，无需配置额外 ConVar 或控制台指令（按地图事件与游戏状态自动生效）。
