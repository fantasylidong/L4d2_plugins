# [ANNE-STA-02] 轻量免数据库局内武器补给商店 (`shop_weapons_lite`)

> 一句话定位：从 `rpg.sp` / `rpg24t.sp` 彻底解耦出来的**零数据库、零外部插件依赖**局内 B 数武器、药品与弹药快捷购买商店，单 `.smx` 即插即用。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-02` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/shop_weapons_lite`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创解耦重构 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | **无**（仅使用 SourceMod 官方标准库 `sdktools`） |
| **互斥提示** | 与全量版 [`ANNE-STA-03` (`anne_rpg`)](../anne_rpg/README.md) 同属 `!buy` 商店体系，**二选一加载即可** |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（直接解压至服务端 `left4dead2/` 目录即可） | [`ANNE-STA-02-shop_weapons_lite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-02-shop_weapons_lite.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件直接放入 `addons/sourcemod/plugins/` 立即生效 | [`shop_weapons_lite.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/shop_weapons_lite/shop_weapons_lite.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或修改武器单价 | [`shop_weapons_lite.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/shop_weapons_lite/shop_weapons_lite.sp) |

## 核心功能与解耦说明

- **彻底剥离重型外部耦合**：原 `rpg.sp` 同时耦合了 MySQL `RPG` 表、`l4d_stats`、`hextags`、`l4d_hats`、`godframecontrol` 等十余项外部组件；本插件专门面向**不想架设 MySQL 数据库、只想让玩家在多特/战役局内用 `!buy` / `!chr` / `!pill` 买枪买药**的轻量服务器。
- **保留经典 Anne B 数体验并增强可配性**：
  - 默认每回合自动发放 `500` B 数、每回合首把 T1 主/副武器免费（`0` B 数）、免费补充弹药（`!ammo`）。
  - 可选开启**杀特/杀 Tank/杀 Witch 动态赚取 B 数**模式（`shop_lite_kill_si_reward` 等）以及**杀特回实血**（`shop_lite_return_blood`）。
  - 修复早期 `rpg24t.sp` 中 `MaxClients` 循环边界漏算最后一名玩家及 `give` 权限位恢复异常等历史缺陷。

## 安装方法

1. 下载 [`ANNE-STA-02-shop_weapons_lite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-02-shop_weapons_lite.zip) 解压至 `left4dead2/`，或仅将 `shop_weapons_lite.smx` 放入 `addons/sourcemod/plugins/`。
2. 执行 `sm plugins load shop_weapons_lite` 或换图即可使用，无需任何数据库或额外配置文件。

## 核心参数与指令（ConVars & Commands）

### 玩家快捷购买指令
| 指令 | 说明 |
| --- | --- |
| `!buy` / `!b` | 打开武器与医疗补给分类主菜单 |
| `!ammo` | 免费补充当前主武器弹药（`0` B 数） |
| `!pen` | 随机购买一把一代木喷或二代铁喷（首把免费，之后 `50` B） |
| `!chr` / `!pum` | 指定购买二代铁喷 / 一代木喷（首把免费，之后 `50` B） |
| `!smg` / `!uzi` / `!mp5` | 指定购买消音 SMG / Uzi / MP5（首把免费，之后 `50` B） |
| `!pill` / `!adren` / `!kit` | 快速购买止痛药丸（`400` B）/ 肾上腺素（`300` B）/ 急救包（`500` B） |

### 配置参数（ConVars）
| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `shop_lite_enable` | `1` | 是否启用轻量局内商店（`0`=关闭，`1`=开启） |
| `shop_lite_start_points` | `500` | 每回合初始发放给每位玩家的 B 数 |
| `shop_lite_max_points` | `2000` | 局内 B 数累积上限 |
| `shop_lite_first_t1_free` | `1` | 每回合首次购买 T1 武器是否免费（`1`=免费白嫖，`0`=按原价） |
| `shop_lite_allow_biggun` | `1` | 是否允许购买 T2 步枪/连喷/狙击等大枪（`0`=仅限 T1 与补给） |
| `shop_lite_allow_special` | `1` | 开放大枪时是否允许购买 M60 与榴弹发射器 |
| `shop_lite_cooldown` | `0.0` | 两次购买之间的冷却时间（秒，`0.0`=无冷却） |
| `shop_lite_kill_si_reward` | `0` | 击杀普通特感奖励的 B 数（`0`=固定回合预算制） |
| `shop_lite_kill_tank_reward` | `0` | 击杀 Tank 奖励全队生还者的 B 数 |
| `shop_lite_kill_witch_reward` | `0` | 击杀 Witch 奖励击杀者的 B 数 |
| `shop_lite_return_blood` | `0` | 击杀特感回复生还者实血点数（`0`=关闭） |
