# [ANNE-SRV-01] Anne 异步数据库连接中心 (`anne_db`)

> **定位**：全服统一异步 MySQL 数据库连接中心与代数计数器防重连风暴守护层，为 RPG、积分、黑名单、跨服聊天与 SourceBans++ 提供共享句柄。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-01` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_db`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | morzlee · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dbi.mysql (SourceMod Built-in)` |
| **可选协同模块** | `ANNE-SRV-07`、`ANNE-SRV-36`、`ANNE-SRV-38`、`ANNE-SRV-39`、`ANNE-SRV-45`、`ANNE-STA-01`、`ANNE-STA-03` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-01-anne_db.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-01-anne_db.zip) |
| **预编译二进制 (`anne_db.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_db.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_db/anne_db.smx) |
| **插件源码 (`anne_db.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_db.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_db/anne_db.sp) |
| **公共头文件 (`anne_db.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`anne_db.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_db.inc) |
| **配置 / SQL 模板 (`databases.cfg.example`)** | 参考模板配置服务端或初始化表结构 | [`databases.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/databases.cfg.example) |

## 核心功能与解耦设计说明

- **单连接复用架构**：集中维护 `databases.cfg` 中的异步数据库连接句柄，避免十余个业务插件各自建立独立 MySQL 连接而耗尽连接池。
- **代数计数器重连卫生（Generation Hygiene）**：严格使用代数计数器校验异步 `Database.Connect` 回调，同一配置绝不允许超过 1 个进行中的重连请求，自动销毁过期旧句柄，且仅在真正断连错误（而非普通 SQL 语法/约束错误）时触发断线重连。
- **标准 Native 接口广播**：对外提供 `AnneDB_GetDatabase`、`AnneDB_IsConnected`、`AnneDB_Reconnect` 等 Native 与连接就绪 Forward，支持所有数据库业务插件按需软依赖接入。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-01-anne_db.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-01-anne_db.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_db.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_db`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `anne_db_charset` | ConVar（默认 `"utf8mb4"`） | 共享连接建立后统一设置的字符集，留空不设置。 |
| `anne_db_keepalive` | ConVar（默认 `"120"`） | 共享连接保活间隔（秒），必须小于 MySQL wait_timeout。0 = 关闭。 |
| `anne_db_request_timeout` | ConVar（默认 `"30"`） | 异步连接请求最长等待秒数，超时后回调失败。 |
| `anne_db_sync_cooldown` | ConVar（默认 `"30"`） | 连接失败后多少秒内同步获取直接返回失败，避免主线程反复阻塞。 |
| `anne_db_version` | ConVar（默认 `"1.0.0"`） | Anne DB Connection Hub version |
| `sm_annedb_status` | 管理员指令 | Show shared database connection status in console. （聊天框 `!annedb_status`） |
| `AnneDB_Connect` | Native 接口 | 供外部插件调用的公共 Native API |
| `AnneDB_ConnectSync` | Native 接口 | 供外部插件调用的公共 Native API |
| `AnneDB_IsManaged` | Native 接口 | 供外部插件调用的公共 Native API |
| `AnneDB_IsProviderConnection` | Native 接口 | 供外部插件调用的公共 Native API |
| `AnneDB_TConnect` | Native 接口 | 供外部插件调用的公共 Native API |
