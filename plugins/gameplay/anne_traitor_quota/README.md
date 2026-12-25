# [ANNE-GP-31] 内鬼模式 MySQL 每日配额与控克封禁服务 (`anne_traitor_quota`)

> **一句话定位**：为 [`ANNE-AI-01` (`infected_control`)](../../ai-spawn/infected_control/README.md) 内鬼模式提供基于 `anne_db` / MySQL 的跨服共享每日内鬼次数配额、SourceBans 管理员剩余有效年限自动加成、配额退还及玩家控克违规封禁冷却服务。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-31` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/anne_traitor_quota`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`AnneHappy`) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md)（MySQL 驱动连接管理）、配套多语言翻译 `infected_control.phrases.txt` |
| **可选联动** | [`ANNE-AI-01` (`infected_control`)](../../ai-spawn/infected_control/README.md)（内鬼模式消费方，通过 `anne_traitor_quota.inc` 软依赖调用）· `sourcebans` 数据库（自动读取 `sb_admins.expires` 计算管理员年限配额加成） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、公共头文件、建表 SQL、数据库模板及全语种翻译，解压至 `left4dead2/` 即可） | [`ANNE-GP-31-anne_traitor_quota.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-31-anne_traitor_quota.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`anne_traitor_quota.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/anne_traitor_quota/anne_traitor_quota.smx) |
| **插件源码 (`.sp` / `.inc` Raw)** | 审阅或二次开发（含私有子模块 `storage.inc`） | [`anne_traitor_quota.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/anne_traitor_quota/anne_traitor_quota.sp) · [`storage.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/anne_traitor_quota/anne_traitor_quota/storage.inc) |
| **公共接口头文件 (`.inc` Raw)** | 供 `infected_control` 等调用方引入（放入 `addons/sourcemod/scripting/include/`） | [`anne_traitor_quota.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_traitor_quota.inc) |
| **建表 SQL 与数据库配置模板** | 初始化 MySQL 数据表与 `databases.cfg` | [`traitor_quota.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/traitor_quota.sql) · [`databases.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/databases.cfg.example) |
| **翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（及 `chi/` 等语种子目录） | [`infected_control.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/infected_control.phrases.txt) · [`chi/infected_control.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/infected_control.phrases.txt) |

---

## 三、核心功能与解耦架构说明

1. **与刷特核心彻底解耦的数据库子服务**：
   - [`infected_control`](../../ai-spawn/infected_control/README.md) 无需直接包含任何 MySQL / DBI 依赖；仅当服务器选装本插件时，内鬼特感接管才会接入跨服持久化每日配额与控克封禁校验，未安装时刷特核心仍可完全独立运行。
2. **双层每日配额与 SourceBans 管理员年限动态加成**：
   - 按自然日（`YYYYMMDD`）自动重置已用次数 `used_count`，采用原子条件 `UPDATE` 防止多服/高并发透支，并在本地维护 `30` 秒会话缓存减少数据库往返。
   - **普通玩家**：享受 `inf_traitor_public_daily_quota`（默认每日 `20` 次）。
   - **管理员（具备 `infected_control_traitor_admin` 覆写或 `ADMFLAG_GENERIC` 权限）**：享受基础配额 `inf_traitor_daily_quota`（默认 `100` 次）；若 `databases.cfg` 配置了 `sourcebans` 库，插件会自动查询 `sb_admins.expires`，**管理员剩余有效期每满 1 整年额外奖励 `+50` 次每日配额**（最高封顶 `10000` 次，缓存 `300` 秒）。
3. **跨服接管 Tank 违规冷却封禁（`tank_block_until`）**：
   - 支持对消极控克/挂机让克的内鬼玩家写入跨服共享的 `tank_block_until` 时间戳并在表缺失该列时自动执行无损 `ALTER TABLE` 升级；封禁期内尝试控克将提示剩余分钟数。
4. **`anne_db` 线程安全共享连接池接入**：
   - 通过 `AnneDB_ConnectSyncCompat` 与 `AnneDB_LockedQuery` / `AnneDB_LockedFastQuery` 复用共享 Sync 通道连接并加锁读取影响行数，避免多线程保活竞争与连接风暴。

---

## 四、安装步骤

1. 确保已安装并配置好 [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md)，并在 `addons/sourcemod/configs/databases.cfg` 中配置好 MySQL 连接节（默认复用 `"l4dstats"`，可选配置 `"sourcebans"`）。
2. 下载 [`ANNE-GP-31-anne_traitor_quota.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-31-anne_traitor_quota.zip)，解压至服务端 `left4dead2/`（插件启动时会自动执行 `CREATE TABLE IF NOT EXISTS`，也可手动导入 `sql/traitor_quota.sql`）。
3. 重启服务器或执行 `sm plugins load anne_traitor_quota`。

---

## 五、核心参数与 Native 接口（ConVars & Natives）

### 1. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `inf_traitor_daily_quota` | `100` | 管理员每日基础内鬼次数配额（在 `sb_admins.expires` 中每剩余满 1 整年自动额外 `+50`，范围 `0 ~ 10000`） |
| `inf_traitor_public_daily_quota` | `20` | 符合条件的非管理员普通玩家每日可用内鬼次数配额（范围 `0 ~ 10000`） |
| `inf_traitor_quota_db` | `l4dstats` | `databases.cfg` 中用于存储跨服内鬼配额的 MySQL 配置节名称 |
| `inf_traitor_quota_table` | `infected_control_traitor_quota` | 存储内鬼每日配额与控克封禁状态的数据表名称（内置安全标识符校验） |

### 2. 对外 Native 接口（`anne_traitor_quota.inc`）

| Native 原型 | 说明 |
| --- | --- |
| `bool AnneTraitorQuota_CanUse(int client, int cost = 1)` | 检查玩家当日剩余内鬼配额是否足以支付 `cost`（不足时自动向玩家发送多语言提示） |
| `bool AnneTraitorQuota_Consume(int client, int cost = 1)` | 原子扣减玩家 `cost` 点当日内鬼配额并更新内存缓存 |
| `bool AnneTraitorQuota_Refund(int client, int cost = 1)` | 退还玩家 `cost` 点当日已用配额（例如接管失败或回合未开始取消） |
| `bool AnneTraitorQuota_CanUseTank(int client)` | 检查玩家当前是否处于控克封禁冷却期外（被封禁时提示剩余分钟数） |
| `bool AnneTraitorQuota_BlockTank(int client, int seconds)` | 对指定玩家施加 `seconds` 秒的跨服控克封禁（仅在延长现有封禁截止时间时更新） |
| `void AnneTraitorQuota_InvalidateClient(int client)` | 主动使指定客户端的本地配额缓存失效，下次校验时强制重读数据库 |
