# [ANNE-STA-01] 玩家积分排行与季度/地图记录核心系统 (`l4d_stats`)

> 一句话定位：23 个内部子模块重构的 L4D2 全模式玩家积分、游玩时长、季度排行榜、地图通关计时记录与带新/无商店奖励核心系统。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-01` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/l4d_stats`） |
| **当前版本** | `1.5.7` |
| **作者 / 来源** | 东 (`fantasylidong`), Mikko Andersson (`muukis`) · 深度模块化重构 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、`clientprefs`、`dbi.mysql`（MySQL `databases.cfg` 中配置 `"l4dstats"`） |
| **可选联动模块** | [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md)（共享数据库连接池，未加载时自动回退原生连接） · [`ANNE-STA-03` (`anne_rpg`)](../anne_rpg/README.md) · [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md) · [`ANNE-STA-08` (`veterans_core`)](../veterans_core/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、多语言翻译、白名单配置、建表 SQL 与 `.inc`） | [`ANNE-STA-01-l4d_stats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-01-l4d_stats.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更新（放入 `addons/sourcemod/plugins/`） | [`l4d_stats.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/l4d_stats/l4d_stats.smx) |
| **主入口源码 (`.sp` Raw)** | 审阅或二次开发（配套 23 个子模块位于同目录 `l4d_stats/*.inc`） | [`l4d_stats.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/l4d_stats/l4d_stats.sp) |
| **公共头文件 (`.inc` Raw)** | 供 RPG / HexTags / Veterans / GlobalChat 调用 Native | [`l4dstats.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4dstats.inc) |
| **数据库建表脚本 (`.sql` Raw)** | 初始化 MySQL `"l4dstats"` 数据库表结构 | [`l4d_stats.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/l4d_stats.sql) |

## 核心功能与模块化架构设计

- **23 子模块清晰分层（`l4d_stats/*.inc`）**：将原上万行单文件彻底拆分为 `stats_score`、`events_players`、`events_team`、`quarter_rank`、`score_log`、`map_records`、`map_whitelist`、`new_player_bonus`、`no_buy_bonus`、`mode_stats`、`persistence`、`api` 等正交模块。
- **单一记账入口不变式（`Stats_ApplyClientScore`）**：所有事件加减分、延迟友伤扣分、带新倍率与无 B 数过关奖励统一经由 `Stats_ApplyClientScore` 原子同步 `players` 总表、地图统计、0.25s 批量 `score_log` 流水、`score_quarter` 季度榜与 `mode_stats` 模式榜，绝不从流水表反推覆盖季度榜。
- **内置可开关特性子模块（全部支持 ConVar 独立启停）**：
  - **季度排行榜 (`quarter_rank.inc`)**：按 `YYYYQ`（如 `20264`）自动切分季度积分、时长与排名，支持 `!top10q` / `!qtop10`。
  - **地图通关记录 v2 (`map_records.inc`)**：通过 `l4d_stats_map_record_policy` 控制关闭、仅记录历史或开启竞速排行榜（缺表时自动优雅降级为传统计时）。
  - **老带新积分倍率 (`new_player_bonus.inc`)**：自动识别时长与积分双低的新玩家，给予带新老玩家或全萌新队伍动态积分倍率加成。
  - **无商店公平过关奖励 (`no_buy_bonus.inc`)**：通过软依赖读取 `anne_rpg` 的 `INDEX_USEBUY` / `INDEX_VALID` 状态，对全程未使用商店 B 数的多特通关队伍发放额外奖励，RPG 插件无需直接写积分库。
- **隐私与站点脱敏**：`l4d_stats_siteurl` 默认值已脱敏为空字符串 `""`，服主可按需填入自己的 Web 排行榜地址。

## 安装方法

1. **导入数据库**：在 MySQL 中创建数据库，导入 [`configs/sql/l4d_stats.sql`](../../../configs/sql/l4d_stats.sql)，并在 `addons/sourcemod/configs/databases.cfg` 中配置 `"l4dstats"` 连接项（参考 [`databases.cfg.example`](../../../configs/sourcemod/databases.cfg.example)）。
2. **解压插件包**：下载 [`ANNE-STA-01-l4d_stats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-01-l4d_stats.zip) 解压覆盖至 `left4dead2/` 目录（自动部署 `.smx`、`translations/*/l4d_stats.phrases.txt` 与 `configs/l4d_stats_map_whitelist.cfg`）。
3. 重启服务器或执行 `sm plugins load l4d_stats`。

## 核心参数与指令（ConVars & Commands）

### 玩家常用指令
| 指令 | 说明 |
| --- | --- |
| `!rank` / `sm_rank` | 查看个人当前总积分、总排名、季度排名与详细战绩面板 |
| `!top10` / `sm_top10` | 查看全服总积分 Top 10 榜单 |
| `!top10q` / `!qtop10` | 查看当前季度积分 Top 10 榜单 |
| `!top10ppm` / `sm_top10ppm` | 查看每分钟得分效率（PPM）Top 10 榜单 |
| `!nextrank` / `sm_nextrank` | 查看距离上一名玩家还差多少积分 |
| `!maptimes` / `!timedmaps` | 查看当前地图通关竞速记录榜 |
| `!rankmenu` / `sm_rankmenu` | 打开积分排名综合菜单 |
| `!rankmute` / `sm_rankmutetoggle` | 切换个人积分加减分聊天提示静音开关 |

### 关键配置参数（ConVars）
| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d_stats_enable` | `1` | 总开关：`1`=启用统计，`0`=全局关闭 |
| `l4d_stats_minhumans` | `1` | 启用积分统计所需的最少真人玩家数（`1~4`） |
| `l4d_stats_siteurl` | `""` | 社区排行榜网页 URL（为空则面板不展示外链） |
| `l4d_stats_dbprefix` | `""` | 数据库表名前缀（默认无前缀） |
| `l4d_stats_announcemode` | `1` | 积分提示模式：`0`=关闭，`1`=仅自己可见，`2`=自己可见+爆头公开，`3`=全服公开 |
| `l4d_stats_quarter_rank_enable` | `1` | 是否启用季度积分榜（`0`=关闭，`1`=开启） |
| `l4d_stats_scorelog_enable` | `1` | 是否启用每次加减分的 `score_log` 批量流水审计（`0`=关闭，`1`=开启） |
| `l4d_stats_map_record_policy` | `-1` | 地图记录策略：`-1`=自动，`0`=关闭，`1`=仅历史，`2`=排行榜+历史 |
| `l4d_stats_newbie_bonus_enable` | `1` | 是否启用老带新与全萌新组队积分倍率加成 |
| `l4d_stats_nobuy_bonus_enable` | `1` | 是否启用全程不使用 RPG 商店 B 数过关的额外奖励 |
