# [ANNE-SRV-38] 聊天记录归档与全指令行为审计系统 (`chatlog`)

> **定位**：面向多服运维后台的 MySQL 双表分离式聊天与行为审计系统：将正常玩家聊天归档至 `chat_log`，同时在命令监听最前层无死角捕获所有 `!` / `/` 聊天命令、`sm_` 控制台命令、`callvote` 踢人投票与玩家进退服事件至 `chat_audit_log`。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-38` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/chatlog`） |
| **当前版本** | `1.5` |
| **作者 / 来源** | venus, 东 (`fantasylidong`) · 深度重构增强版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dbi.mysql`（SourceMod 官方内置 MySQL 驱动，需在 `databases.cfg` 配置 `chatlog` 连接段） |
| **可选协同依赖** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md)（共享全服 `utf8mb4` 连接句柄） · `geoip`（SourceMod 官方内置扩展，可选记录进服玩家国家二字码） |
| **关联模块** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md) · [`ANNE-SRV-39` (`global_chat`)](../global_chat/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、`chatlog.sql` 与 `databases.cfg.example`，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-38-chatlog.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-38-chatlog.zip) |
| **预编译二进制 (`chatlog.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`chatlog.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/chatlog/chatlog.smx) |
| **插件源码 (`chatlog.sp`)** | 代码审阅或二次开发 | [`chatlog.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/chatlog/chatlog.sp) |
| **建表脚本 (`chatlog.sql`)** | MySQL 预建表参考（插件启动后亦会自动执行 `CREATE TABLE IF NOT EXISTS`） | [`chatlog.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/chatlog.sql) |
| **数据库模板 (`databases.cfg.example`)** | `databases.cfg` 中 `chatlog` 区块配置参考 | [`databases.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/databases.cfg.example) |

## 核心功能与 Anne 定制增强说明

1. **三表职责解耦与分级自动生命周期清理**：
   - **`chat_log`（纯净聊天表）**：仅记录不含 `!` / `/` 前缀的玩家正常公屏/队内聊天（保留 `basecomm` 禁言拦截优先级），默认自动保留 **12 个月**（`sm_chatlog_cleartable_duration "12 MONTH"`）。
   - **`chat_audit_log`（指令与操作审计表）**：记录玩家进退服（含断线原因、IP、GeoIP 国家码）、`!` / `/` 聊天指令、全部 `sm_` 控制台指令、`callvote Kick` 投票发起详情（自动解析被投目标名字与 SteamID）、安全门开关与闲置命令，默认自动保留 **1 个月**（`sm_chatlog_audit_duration "1 MONTH"`），每 6 小时自动巡检清理过期行并严格校验 SQL `INTERVAL` 表达式防注入。
   - **`chat_audit_ignore`（动态审计过滤规则表）**：内置百余条高频无害只读/外观命令（如 `rank`、`mvp`、`hud`、`ready`、`hat` 等）自动种子写入数据库，并支持后台随时增删 `cmd`（命令名）或 `keyword`（关键词）过滤规则，多服每 60 秒（有人在线时）自动热同步。
2. **前置无死角命令捕获**：
   - 直接通过 `AddCommandListener` 前置挂载 `say` / `say_team` 与全局 `""` 监听，避免命令被 `bequiet` 或其他静默拦截插件提前吞掉而漏记审计日志，同时具备同 Tick 去重保护防止聊天触发 `sm_` 命令时重复记两行。
3. **`anne_db` 共享连接与 `utf8mb4` 全表情兼容**：
   - 通过 `AnneDB_ConnectSyncCompat("chatlog", ...)` 与 `AnneDB_SetCharsetIfOwned(..., "utf8mb4")` 对接数据库连接中心，遇到断连错误自动标记失效并在下一周期恢复。

## 安装方法

1. **配置数据库**：在 `addons/sourcemod/configs/databases.cfg` 中添加名为 `"chatlog"` 的 MySQL 数据库配置段（参考 `databases.cfg.example`）。
2. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-38-chatlog.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-38-chatlog.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. **加载生效**：重启服务器或执行 `sm plugins load chatlog`（首次连接会自动创建 `chat_log`、`chat_audit_log`、`chat_audit_ignore` 三张表并注入默认过滤规则，配置文件自动生成于 `cfg/sourcemod/chatlog.cfg`）。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `chatlog.sp`） |
| --- | --- | --- |
| `sm_chatlog_cleartable_enabled` | `"1"` | 是否启用 `chat_log` 历史聊天表定期自动清理（`1` 开启 / `0` 关闭） |
| `sm_chatlog_cleartable_duration` | `"12 MONTH"` | `chat_log` 聊天记录保留时长（MySQL `INTERVAL` 安全格式，如 `12 MONTH`、`90 DAY`） |
| `sm_chatlog_audit_enabled` | `"1"` | 是否启用 `chat_audit_log` 指令与进退服行为审计记录（`1` 开启 / `0` 关闭） |
| `sm_chatlog_audit_lifecycle` | `"0"` | 当服内有真人玩家时，是否额外将 `map_start` / `map_end` / `round_start` / `round_end` 写入审计表 |
| `sm_chatlog_audit_duration` | `"1 MONTH"` | `chat_audit_log` 行为审计记录保留时长（默认 `1 MONTH` 自动滚动清理） |
| `sm_chatlog_reload_ignore` | 管理员指令 (`ADMFLAG_CONFIG`) | 立即从数据库 `chat_audit_ignore` 表重新拉取最新的命令与关键词审计屏蔽规则 |
