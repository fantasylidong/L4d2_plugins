# [ANNE-SRV-45] SourceBans++ Anne 增强版封禁与禁言管理套件 (`sbpp_anne_suite`)

> **定位**：面向多服集群统一权限、封禁、禁言与举报治理的 **SourceBans++ `1.6.4` Anne 生产增强版五合一套件**，深度集成 `anne_db` 异步连接池复用，并扩展了**单 IP + `/24` + `/16` CIDR 网段封禁一次 SQL 联查拦截**。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-45` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/sbpp_anne_suite`） |
| **当前版本** | `1.6.4`（含 Anne 连接共享与 CIDR 网段封禁增强） |
| **作者 / 来源** | SourceBans Development Team, SourceBans++ Dev Team, `AnneHappy` · 深度定制增强套件 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dbi.mysql` / `dbi.sqlite`（SourceMod 内置数据库驱动） + `adminmenu` / `basecomm`（SourceMod 官方基础组件） |
| **可选协同依赖** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md)（共享 `sourcebans` 数据库连接句柄，消除单服多插件重复建连） · `ANNE-FIX-28` (`lilac_anticheat_anne` 自动反作弊封禁联动) |
| **关联模块** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md) · `ANNE-FIX-28` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整套件包 (`.zip`)** | 推荐首次安装（一次性打包全部 5 个 `.smx`、公共 `.inc`、`databases.cfg.example` 与 35 份多语种翻译，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-45-sbpp_anne_suite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-45-sbpp_anne_suite.zip) |
| **1. 封禁主核心 (`sbpp_main.smx` / `.sp`)** | 账号/IP/CIDR 封禁拦截、管理员 SQL 同步与离线缓存 | [`sbpp_main.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_main.smx) · [`sbpp_main.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_main.sp) |
| **2. 语音文字禁言 (`sbpp_comms.smx` / `.sp`)** | 跨服持久化禁麦（Mute）与禁打字（Gag）管理 | [`sbpp_comms.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_comms.smx) · [`sbpp_comms.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_comms.sp) |
| **3. 违规历史核查 (`sbpp_checker.smx` / `.sp`)** | 玩家进服自动播报历史封禁/禁言次数并支持 `!listbans` / `!listcomms` 查询 | [`sbpp_checker.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_checker.smx) · [`sbpp_checker.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_checker.sp) |
| **4. 本地管理配置桥 (`sbpp_admcfg.smx` / `.sp`)** | 解析 `sb_admins.cfg` 与 `sb_admin_groups.cfg` 本地/备份管理员组 | [`sbpp_admcfg.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_admcfg.smx) · [`sbpp_admcfg.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_admcfg.sp) |
| **5. 玩家违规举报 (`sbpp_report.smx` / `.sp`)** | 提供 `!report` 游戏内交互式选人举报并写入 SourceBans 后台 | [`sbpp_report.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_report.smx) · [`sbpp_report.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/sbpp_anne_suite/sbpp_report.sp) |
| **公共头文件 (`sourcebanspp.inc` / `sourcecomms.inc`)** | 供反作弊与服管模块调用 `SBPP_BanPlayer` / `SourceComms_SetClientMute` 等 Native | [`sourcebanspp.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/sourcebanspp.inc) · [`sourcecomms.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/sourcecomms.inc) |

## 核心功能与 Anne 生产环境定制增强

原生 SourceBans++ 在大型 L4D2 集群运行中面临两大痛点：**其一**，`sbpp_main`、`sbpp_comms`、`sbpp_checker` 三个插件各自独立向 MySQL 发起连接（20 台服即占用 60 条常驻连接）；**其二**，面对动态拨号恶意炸服者的网段封禁，原生仅匹配精确单 IP 字符串。Anne 套件对此做了针对性升级：

1. **`anne_db` 共享数据库连接池无缝对接**：
   - `sbpp_main`、`sbpp_comms`、`sbpp_checker` 全面改用 `AnneDB_ConnectCompat` / `AnneDB_TConnectCompat("sourcebans", ...)`，并通过 `AnneDB_IsShared` 与 `AnneDB_SetCharsetIfOwned` 智能管理连接所有权与字符集设置。
   - 配合 [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md) 使用时，同服多个 SBPP 子插件与业务库（若同物理实例）自动共享同一条底层 MySQL 连接；未安装 `anne_db` 时亦100% 兼容回退至独立连接模式。
2. **单 IP + `/24` + `/16` CIDR 网段封禁极速联查**：
   - 在 `sbpp_main` 入服封禁校验与 `sbpp_checker` 历史封禁核查中，当玩家以 IPv4 地址 `A.B.C.D` 连入时，自动展开为索引友好的 `ip IN ('A.B.C.D', 'A.B.C.0/24', 'A.B.0.0/16')` 精确集合查询（同时在 `sm_banip` / `sm_addban` 支持录入 `/24` 与 `/16` CIDR 网段），无需全表扫描即可精准拦截恶意动态 IP 段，同时保持 SQL 索引命中率。
3. **五组件职责清晰、支持按需裁剪**：
   - `sbpp_main.smx`（必需核心）：接管 `sm_ban`、`sm_banip`、`sm_addban`、`sm_unban`、`sb_reload` 与管理员权限拉取，当 MySQL 临时断连时自动回退本地 SQLite 临时封禁队列。
   - `sbpp_comms.smx`（推荐）：接管语音/文字禁言并对外暴露 `sourcecomms` Native。
   - `sbpp_checker.smx`、`sbpp_admcfg.smx`、`sbpp_report.smx`（可选配套）：可按服务器管理需求全部保留或仅选装所需模块。

## 安装方法

1. **数据库与配置准备**：
   - 部署 SourceBans++ Web 面板并初始化数据库后，在服务端 `addons/sourcemod/configs/databases.cfg` 中添加 `"sourcebans"` 数据库连接段（参考 `databases.cfg.example`）。
   - 确保服务端 `addons/sourcemod/configs/sourcebans/sourcebans.cfg`（及使用 `sbpp_comms` 时的 `sourcecomms.cfg`）中的 `ServerID` 已按面板分配正确配置，并将 SourceMod 官方默认的 `basebans.smx` 移入 `plugins/disabled/` 以避免 `sm_ban` 指令冲突。
2. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-45-sbpp_anne_suite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-45-sbpp_anne_suite.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. **加载生效**：重启服务器，或依次执行 `sm plugins load sbpp_main`、`sbpp_comms`、`sbpp_checker`、`sbpp_admcfg`、`sbpp_report`。

## 核心参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 所属模块 / 权限 | 说明（核验自 `sbpp_*.sp`） |
| --- | --- | --- |
| `sm_ban <#userid\|名字> <分钟\|0> [原因]` | `sbpp_main` (`ADMFLAG_BAN`) | 封禁在线玩家并同步写入 SourceBans 数据库（`0` 为永久封禁） |
| `sm_banip <分钟\|0> <IP\|CIDR\|#userid> [原因]` | `sbpp_main` (`ADMFLAG_BAN`) | 按单 IP 或 `x.x.x.0/24`、`x.x.0.0/16` CIDR 网段封禁 |
| `sm_addban <分钟\|0> <SteamID> [原因]` | `sbpp_main` (`ADMFLAG_RCON`) | 离线添加 SteamID 封禁（示例格式：`STEAM_1:0:00000000`） |
| `sm_unban <SteamID\|IP\|CIDR>` | `sbpp_main` (`ADMFLAG_UNBAN`) | 解除指定 SteamID、单 IP 或 CIDR 网段的封禁 |
| `sb_reload` | `sbpp_main` / `sbpp_checker` (`ADMFLAG_RCON`) | 重新加载 `sourcebans.cfg` 配置与自定义封禁原因菜单 |
| `sm_rehash` | `sbpp_main` (服务端指令) | 触发重新从 SourceBans 数据库同步管理员与权限组列表 |
| `sm_comms` (`!comms`) | `sbpp_comms` (玩家指令) | 查看自己当前的语音（Mute）与文字（Gag）禁言状态与剩余时长 |
| `sc_fw_block` / `sc_fw_ungag` / `sc_fw_unmute` | `sbpp_comms` (服务端指令) | 供 SourceBans++ Web 面板通过 RCON 远程即时下发或解除玩家禁言 |
| `sm_listbans <#userid\|名字>` | `sbpp_checker` (`ADMFLAG_BAN`) | 在控制台列出目标玩家关联账号及同 IP / 网段的历史封禁记录 |
| `sm_listcomms <#userid\|名字>` | `sbpp_checker` (`ADMFLAG_CHAT`) | 在控制台列出目标玩家的历史禁麦/禁言处罚记录 |
| `sm_report` (`!report`) | `sbpp_report` (玩家指令) | 打开违规举报菜单（选择举报对象与违规原因提交至后台） |
| `sbpp_report_cooldown` | `sbpp_report` (默认 `"60.0"`) | 同一玩家两次提交 `!report` 举报之间的冷却时间（秒） |
| `sbpp_report_minlen` | `sbpp_report` (默认 `"10"`) | 玩家自定义输入举报原因时的最短字符长度限制 |
