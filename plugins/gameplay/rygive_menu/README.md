# [ANNE-GP-20] 管理员多功能物资刷取与调试菜单 (`rygive_menu`)

> 一句话定位：功能全面的管理员刷枪/近战/医疗补给、生成特感/Bot、复活传送与调试菜单，内置普通管理员单局配额限制并与 RPG / !noff 软解耦联动。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-20` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/rygive_menu`） |
| **当前版本** | `1.2.5` |
| **作者 / 来源** | sorallll, morzlee (Anne 配额与软联动版) · Anne 深度解耦版（剥离 `!noff` 为独立插件 `ANNE-GP-21`，全部外围插件均采用可选软连接） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData 签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-21` 管理员自身友伤开关 (`!noff`)](../admin_noff/README.md)（可选联动，安装后自动出现在杂项菜单） · [`ANNE-STA-03` RPG 商店核心](../../stats-rpg/anne_rpg/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-20-rygive_menu.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-20-rygive_menu.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`rygive.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/rygive_menu/rygive.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`rygive.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/rygive_menu/rygive.sp) |
| **配套签名文件 (`gamedata` Raw)** | 必装，放入 `addons/sourcemod/gamedata/` | [`rygive.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/rygive.txt) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`rygive.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/rygive.phrases.txt) |

## 核心功能与解耦设计说明

- **全品类物资与实体管理面板**：通过 `!rygive` 一键呼出分类菜单，覆盖全部主副枪械、14 种近战武器、医疗与投掷物、特殊升级弹药包、生成指定特感/Tank/Witch、复活死亡生还者、阵营切换与起点/终点传送。
- **分级权限与防滥刷配额保护**：针对免疫等级 `<= 90` 的普通协管员，在多特刷特服中自动启用每回合总操作限额（20 次）与升级弹药包限额（3 个），并在装有 `rpg` 积分系统时自动标记当回合不计入无商店/排行榜加分。
- **彻底解耦 `!noff` 与全软连接架构**：原先内嵌的 `!noff` 自身友伤开关已独立拆分为零依赖插件 [`ANNE-GP-21` (`admin_noff`)](../admin_noff/README.md)；当同时安装 `admin_noff` 时，`!rygive`「杂项」子菜单自动显示实时自身友伤开关快捷项，未装时干净隐藏；`rpg`、`WeaponHandling`、`infected_control`、`versus_coop_mode` 亦全部通过 `LibraryExists` 软探测，可完全独立运行。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-20-rygive_menu.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-20-rygive_menu.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`rygive.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/rygive_menu/rygive.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load rygive` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `sm_rygive` | `(管理员指令)` | 打开管理员多功能物资发放与玩家/特感调试主菜单（默认权限 `ADMFLAG_CHAT`） |
