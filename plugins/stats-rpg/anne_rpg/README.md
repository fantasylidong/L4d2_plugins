# [ANNE-STA-03] Anne 全功能 MySQL RPG 天赋与商店系统 (`anne_rpg`)

> 一句话定位：支持出门近战持久化、杀特回血开关、后坐力/副武器切换偏好、生还者喜好角色、积分段位发光轮廓/皮肤染色与局内 B 数购买的全功能 RPG 核心。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-03` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/anne_rpg`） |
| **当前版本** | `2.2.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dbi.mysql`（推荐在 `databases.cfg` 中配置 `"rpg"` 数据库项；无库时亦可降级运行局内菜单） |
| **可选软依赖 (`#undef REQUIRE_PLUGIN`)** | [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md) · [`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md) · [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md) · `l4d_hats` · `l4d_random_beam_item` · `punch_angle` · `l4d2_hitsound` · `damage_show` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `rpg.smx`、多语言翻译、建表与迁移 SQL、`rpg.inc`） | [`ANNE-STA-03-anne_rpg.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-03-anne_rpg.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更新（放入 `addons/sourcemod/plugins/rpg.smx`） | [`rpg.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/anne_rpg/rpg.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`rpg.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/anne_rpg/rpg.sp) |
| **公共头文件 (`.inc` Raw)** | 供 `l4d_stats`、`join`、`punch_angle`、`mode_guide_menu` 调用 Native | [`rpg.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/rpg.inc) |
| **数据库建表脚本 (`.sql` Raw)** | 初始化 `RPG` 表结构与增量迁移字段 | [`rpg.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/rpg.sql) · [`rpg_migrations.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/rpg_migrations.sql) |

## 核心功能与软依赖解耦说明

- **全套玩家个性化数据持久化**：跨服保存玩家出门近战/副武器（`MELEE_DATA`）、拾取副武器自动切换（`PICKUP_SECONDARY`）、杀特回血开关（`BLOOD_DATA`）、后坐力抖动偏好（`RECOIL`）、生还者多优先级角色偏好（`SURVIVOR_PREF`）、引导弹窗开关（`ANNE_GUIDE_PROMPT`）、轮廓颜色（`GLOW`）与皮肤染色（`SKIN`）。
- **100% 软依赖动态感知（不强制捆绑外观插件）**：
  - 通过 `#undef REQUIRE_PLUGIN` + `OnLibraryAdded` / `OnLibraryRemoved` + `GetFeatureStatus` 运行时探测外部插件：未安装 `l4d_hats`、`hextags_lite`、`l4d_random_beam_item`、`l4d2_hitsound` 或 `damage_show` 时自动隐藏对应子菜单入口，**绝不报错或中断核心功能**。
  - 若同时加载了独立称号桥接模块 [`ANNE-STA-04` (`rpg_cosmetics_tags`)](../rpg_cosmetics_tags/README.md)，本插件自动将 `!setch` / `!unsetch` / `!applytags` 交由独立模块接管；若只想用零数据库的纯局内买枪商店，请直接改选 [`ANNE-STA-02` (`shop_weapons_lite`)](../shop_weapons_lite/README.md)。
- **公平计分协同接口**：对外暴露 `L4D_RPG_GetGlobalValue(INDEX_USEBUY / INDEX_VALID)` 等 Native，供 `l4d_stats` 判定“无 B 数公平通关奖励”，RPG 自身不再越权直接改写 `players` 积分表。

## 安装方法

1. 在 MySQL 中执行 [`configs/sql/rpg.sql`](../../../configs/sql/rpg.sql)（已有旧表可补充执行 [`rpg_migrations.sql`](../../../configs/sql/rpg_migrations.sql)，插件启动时亦会自动检查并补齐新增列），并在 `addons/sourcemod/configs/databases.cfg` 中配置 `"rpg"` 数据库项。
2. 下载 [`ANNE-STA-03-anne_rpg.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-03-anne_rpg.zip) 解压覆盖至 `left4dead2/`。
3. 重启服务器或执行 `sm plugins load rpg`。

## 核心参数与指令（ConVars & Commands）

### 玩家与管理员指令
| 指令 | 说明 |
| --- | --- |
| `!buy` / `!rpg` | 打开 RPG 商店、出门武器、个人偏好与外观综合主菜单 |
| `!ammo` / `!pill` | 快速补充弹药 / 购买止痛药 |
| `!pen` / `!chr` / `!pum` | 快速随机单喷 / 二代铁喷 / 一代木喷 |
| `!smg` / `!uzi` / `!mp5` | 快速购买消音 SMG / Uzi / MP5 |
| `!setch` / `!unsetch` / `!applytags` | 设置 / 清除 / 重新佩戴自定义称号（需加载 `hextags` 或 `hextags_lite`） |
| `sm_rpginfo` / `sm_rpgglowdebug` | *(Root 管理员)* 查看玩家 RPG 持久化数据与轮廓排名权限诊断信息 |

### 配置参数（ConVars）
| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `shop_enable` | `0` | 是否启用出门近战发放与局内商店购买（`1`=开启，`0`=竞技纯净关闭） |
| `rpg_allow_UseB` | `1` | 是否允许消费 `>0` B 数的付费道具（`0`=仅允许 `0` B 免费项） |
| `rpg_allow_biggun` | `0` | 商店是否允许购买 T2 大枪 |
| `rpg_allow_glow` | `1` | 是否启用生还者发光轮廓功能 |
| `ReturnBlood` | `0` | 是否开启杀特回复实血机制 |
| `rpg_antikick_enable` | `1` | 是否启用管理员防投票踢/防越级踢保护 |
