# [ANNE-SRV-39] Anne 跨服全服聊天、找队友广播与地图纪录通报 (`global_chat`)

> **定位**：基于共享 MySQL 数据表的轻量跨服通信中枢：提供跨服公屏聊天（`!qf`）、面向全集群旁观玩家的找队友招募通知（`!zd` 聊天 + 屏幕 HUD 同步显示）、按 `l4d_stats` 积分分档的每日发言配额，以及供统计插件调用的跨服破纪录广播 Native。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-39` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/global_chat`） |
| **当前版本** | `1.1.1` |
| **作者 / 来源** | `AnneHappy` · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dbi.mysql`（SourceMod 官方内置 MySQL 驱动） |
| **可选协同依赖** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md)（共享连接与代数防重入重连） · `ANNE-STA-01` (`l4d_stats` 积分分档配额与破纪录通报) · [`ANNE-SRV-36` (`blacklist`)](../blacklist/README.md)（自动按个人黑名单过滤跨服发言） |
| **关联模块** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md) · [`ANNE-SRV-36` (`blacklist`)](../blacklist/README.md) · [`ANNE-SRV-38` (`chatlog`)](../chatlog/README.md) · `ANNE-STA-01` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、公共 `.inc`、建表 SQL、数据库模板及 12 份多语言翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-39-global_chat.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-39-global_chat.zip) |
| **预编译二进制 (`global_chat.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`global_chat.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/global_chat/global_chat.smx) |
| **插件源码 (`global_chat.sp`)** | 代码审阅或二次开发 | [`global_chat.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/global_chat/global_chat.sp) |
| **公共头文件 (`global_chat.inc`)** | 供其他插件调用 `GlobalChat_Broadcast` / `GlobalChat_BroadcastMapRecord` | [`global_chat.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/global_chat.inc) |
| **建表脚本 (`global_chat.sql`)** | 跨服消息与每日配额 MySQL 表结构 | [`global_chat.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/global_chat.sql) |
| **多语言翻译 (`global_chat.phrases.txt`)** | 基础翻译文件（完整多语种及配套 `l4d_stats.phrases.txt` 见 `.zip` 包） | [`global_chat.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/global_chat.phrases.txt) |

## 核心功能与架构设计

1. **零外部守护进程的纯 MySQL 跨服消息总线**：
   - 无需额外部署 Redis 或独立中转网关，多台 L4D2 服务器仅需在 `databases.cfg` 指向同一 MySQL 库（默认配置名 `globalchat`）即可互通。
   - 内置活跃/空服双速自适应轮询：服内有真人时按 `sm_qf_poll_interval`（默认 `5s`）拉取增量消息并支持本地即时回显防重缓存（`LOCAL_ECHO_CACHE_SIZE`）；空服无人时自动降频至 `sm_qf_idle_poll_interval`（默认 `30s`），极低数据库开销。
2. **双通道消息分流：全服聊天 (`!qf`) + 找队友招募 (`!zd`)**：
   - `!qf <内容>`（别名 `!quanfu`）：向集群所有开启接收的在线玩家广播跨服聊天消息（自动附带来源服名）。
   - `!zd [备注]`（别名 `!zudui` / `!zdy`）：专为缺人房间设计的跨服招募广播，自动附带当前服名、地图与空位信息推送给其他服务器的旁观玩家（聊天框 + HUD 同步醒目提示），不打扰正在紧张战斗的对局玩家。
   - 玩家可通过 `!qfmenu` / `!zdmenu` 随时自主开关接收状态。
3. **积分阶梯每日配额 + 黑名单联动过滤**：
   - 软联动 `l4d_stats`：按普通玩家、`100W`、`500W`、`1000W`、`2000W` 积分及普通管理员（`b` 权限）自动阶梯式提升每日 `!qf` 与 `!zd` 可用次数（`z` 权限无限次）；未安装 `l4d_stats` 时自动统一按普通默认配额运行。
   - 开启 `sm_qf_blacklist_filter 1` 时，自动定时同步 `ANNE-SRV-36 (blacklist)` 的 `player_blocks` 表缓存，若接收方已拉黑发送者 `SteamID64`，跨服聊天与找队友消息将在本地静默过滤。
4. **跨服系统广播与地图破纪录 Native**：
   - 注册 `global_chat` 库，提供 `GlobalChat_Broadcast`（通用系统广播）与 `GlobalChat_BroadcastMapRecord`（多语言参数化通关破纪录全服喜报）。
   - 数据库连接严格遵循 `anne_db` 异步代数计数器（`g_iDatabaseGeneration`）与断连重连规范，跨图保持连接不断开。

## 安装方法

1. **配置数据库**：在 `addons/sourcemod/configs/databases.cfg` 中添加 `"globalchat"` MySQL 配置段（若启用黑名单过滤且分库，同时确认 `"l4dstats"` 配置段存在），并可执行 `sql/global_chat.sql` 初始化表结构。
2. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-39-global_chat.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-39-global_chat.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. **加载生效**：重启服务器或执行 `sm plugins load global_chat`（自动生成 `cfg/sourcemod/global_chat.cfg`）。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `global_chat.sp`） |
| --- | --- | --- |
| `sm_qf_enabled` | `"1"` | 全服聊天与跨服广播总开关（`1` 开启 / `0` 关闭） |
| `sm_qf_database` | `"globalchat"` | `databases.cfg` 中全服聊天使用的数据库配置名称 |
| `sm_qf_poll_interval` | `"5.0"` | 服内有真人玩家时的增量消息轮询间隔（秒，`2.0~30.0`） |
| `sm_qf_idle_poll_interval` | `"30.0"` | 服内无真人玩家时的低频轮询间隔（秒，`5.0~300.0`） |
| `sm_qf_poll_batch` | `"30"` | 单次轮询最多拉取的消息条数（`1~200`） |
| `sm_qf_cleanup_interval` | `"21600"` | 自动清理过期跨服聊天记录的周期（秒，默认 6 小时） |
| `sm_qf_retention_days` | `"7"` | 跨服聊天消息在数据库中的保留天数（`0` = 不自动清理） |
| `sm_qf_prefix` | `"[全服]"` | 普通跨服聊天消息显示前缀 |
| `sm_qf_show_global` | `"1"` | 本服玩家是否接收跨服普通聊天与上线提示（`1/0`） |
| `sm_zd_show_global` | `"1"` | 本服旁观玩家是否接收跨服找队友招募提示（`1/0`） |
| `sm_qf_blacklist_filter` | `"1"` | 是否按 `l4d2_blacklist` 屏蔽关系自动过滤跨服消息（`1/0`） |
| `sm_qf_blacklist_database` | `"l4dstats"` | 读取黑名单关系使用的 `databases.cfg` 配置名 |
| `sm_qf_blacklist_table` | `"player_blocks"` | 读取黑名单关系的数据表名 |
| `sm_qf_blacklist_refresh_interval` | `"60.0"` | 刷新当前在线玩家黑名单内存缓存的间隔秒数（`10.0~600.0`） |
| `sm_qf_limit_default` / `1m` / `5m` / `10m` / `20m` / `kick_admin` | `3 / 5 / 10 / 20 / 30 / 50` | 普通玩家 / `100W~2000W` 各积分档 / 普通管理员每日全服聊天次数上限 |
| `sm_zd_limit_default` / `1m` / `5m` / `10m` / `20m` / `kick_admin` | `3 / 5 / 10 / 20 / 30 / 50` | 普通玩家 / `100W~2000W` 各积分档 / 普通管理员每日找队友广播次数上限 |
| `sm_qf` / `sm_quanfu` (`!qf <内容>`) | 玩家指令 | 发送一条跨服全服聊天消息 |
| `sm_zd` / `sm_zudui` / `sm_zdy` (`!zd [备注]`) | 玩家指令 | 发送一条跨服找队友招募广播至全集群旁观玩家 |
| `sm_qfmenu` / `sm_qfadmin` / `sm_zdmenu` | 玩家指令 | 打开跨服聊天与找队友通知个人接收偏好菜单 |
