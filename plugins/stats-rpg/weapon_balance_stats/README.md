# [ANNE-STA-11] 枪械平衡低开销遥测与个人分武器统计 (`weapon_balance_stats`)

> 一句话定位：以内存分桶聚合 + 回合结算异步刷盘实现的超低开销枪械命中、伤害、爆头与个人每日分武器战绩统计系统。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-11` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/weapon_balance_stats`） |
| **当前版本** | `1.5.2` |
| **作者 / 来源** | `morzlee` · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、`dbi.mysql` |
| **可选联动** | [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md) · [`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md) · `l4d2_weapon_attributes` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、建表 SQL、`databases.cfg.example` 与 `.inc`） | [`ANNE-STA-11-weapon_balance_stats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-11-weapon_balance_stats.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_weapon_balance_stats.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/weapon_balance_stats/l4d2_weapon_balance_stats.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_weapon_balance_stats.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/weapon_balance_stats/l4d2_weapon_balance_stats.sp) |
| **公共头文件 (`.inc` Raw)** | 供外部模式插件标注当前武器配置预设标识 | [`l4d2_weapon_balance_stats.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_weapon_balance_stats.inc) |
| **数据库建表脚本 (`.sql` Raw)** | 初始化枪械遥测与个人每日分武器表 | [`weapon_balance_stats.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/weapon_balance_stats.sql) |

## 核心功能说明

- **零热路径 SQL 阻塞**：战斗过程中全部在固定大小内存桶中累计开火数、命中数、爆头数、特感/小僵尸/Tank/Witch 有效伤害（自动剔除友伤污染），仅在回合结束或切图时批量异步写入数据库。
- **多武器配置隔离（`1.5.2`）**：按当前激活的武器属性配置（如 `AnneHappy`、`ZoneMod`、`AnneHappyPlus`）和自然日隔离全局枪械表现与个人分武器统计，避免不同数值环境混算。
- **断线落盘容灾**：当数据库瞬断写入失败时，自动将失败 SQL 转储至 `addons/sourcemod/data/weapon_balance_failed_*.sql` 防止统计丢失。

## 安装方法

1. 在 MySQL 数据库（默认复用 `"l4dstats"` 连接配置）中导入 [`configs/sql/weapon_balance_stats.sql`](../../../configs/sql/weapon_balance_stats.sql)。
2. 下载 [`ANNE-STA-11-weapon_balance_stats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-11-weapon_balance_stats.zip) 解压覆盖至 `left4dead2/`。
3. 执行 `sm plugins load l4d2_weapon_balance_stats`。

## 核心配置参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sm_weapon_balance_enable` | `1` | 是否启用全局枪械平衡数据采样统计（`1`=开启，`0`=关闭） |
| `sm_weapon_balance_db_conf` | `"l4dstats"` | `databases.cfg` 中使用的数据库配置名 |
| `sm_weapon_balance_db_prefix` | `""` | 枪械平衡统计表名前缀 |
| `sm_weapon_balance_min_humans` | `1` | 场上至少有多少名真人生还者时才计入统计 |
| `sm_weapon_balance_player_enable` | `1` | 是否启用玩家个人分武器每日战绩统计（`1`=开启，`0`=关闭） |
| `sm_weapon_balance_player_min_shots` | `20` | 单回合开火少于该次数时不写入 `player_combat_rounds` 明细表 |
