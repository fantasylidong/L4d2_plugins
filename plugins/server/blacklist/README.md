# [ANNE-SRV-36] 玩家双向黑名单与同服隔离系统 (`blacklist`)

> **定位**：基于 MySQL / SQLite 自动适配持久化的玩家自助屏蔽与双向同服隔离插件，采用“当前会话不踢人、下次入服生效”防滥用机制，并与全服聊天共享 `player_blocks` 数据表。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-36` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/blacklist`） |
| **当前版本** | `1.3.1` |
| **作者 / 来源** | `morzlee` / `AnneHappy` · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dbi.mysql` 或 `dbi.sqlite`（SourceMod 官方内置数据库驱动） |
| **可选协同依赖** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md)（共享数据库连接池，未安装时自动回退原生异步重连） · [`ANNE-SRV-39` (`global_chat`)](../global_chat/README.md)（共享 `player_blocks` 表过滤跨服聊天发言） |
| **关联模块** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md) · [`ANNE-SRV-39` (`global_chat`)](../global_chat/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、建表 SQL、数据库模板与 6 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-36-blacklist.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-36-blacklist.zip) |
| **预编译二进制 (`l4d2_blacklist.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_blacklist.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/blacklist/l4d2_blacklist.smx) |
| **插件源码 (`l4d2_blacklist.sp`)** | 代码审阅或二次开发 | [`l4d2_blacklist.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/blacklist/l4d2_blacklist.sp) |
| **建表脚本 (`player_blocks.sql`)** | MySQL 手动预建表参考（插件亦支持连接后自动建表） | [`player_blocks.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/player_blocks.sql) |
| **数据库模板 (`databases.cfg.example`)** | `databases.cfg` 连接段配置参考 | [`databases.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/databases.cfg.example) |
| **多语言翻译 (`l4d2_blocklist.phrases.txt`)** | 基础翻译文件（完整 `chi/zho/jp/ko/vi` 多语种见 `.zip` 包） | [`l4d2_blocklist.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_blocklist.phrases.txt) |

## 核心功能与 Anne 架构亮点

1. **防恶意踢人：按会话延迟生效（Delayed Session Activation）**：
   - 以 `SteamID64` 追踪每位玩家本次在服连续会话的起始时间戳（跨章节换图不重置，仅断线离服后清除）。
   - 若 A 在对局中途现场拉黑已在服内的 B，**不会导致 B 当场或换图时被踢出**，彻底杜绝将黑名单当作免投票踢人工具滥用；隔离规则仅在双方断开后下一次尝试同服加入时生效。
2. **双向不共存隔离（`sm_bl_mutual`）**：
   - 默认开启双向互斥：无论是“被在场玩家拉黑的人尝试加入”，还是“拉黑了在场某位玩家的人尝试加入”，均自动拦截并提示换服，避免双方同局冲突。
3. **MySQL / SQLite 双驱动自适应 + `anne_db` 连接复用**：
   - 接入 `AnneDB_ConnectCompat` 兼容层：若安装了 `ANNE-SRV-01 (anne_db)`，自动共享全服去重连接句柄；连接成功后自动探测底层驱动类型（MySQL 或 SQLite）并执行对应语法的 `CREATE TABLE IF NOT EXISTS` 自动建表。
4. **分级配额、免疫保护与交互菜单**：
   - 普通玩家默认拥有 `3` 个屏蔽名额，具备指定管理员 Flag（默认 `b`）的用户享有 `10` 个名额；具备根权限（默认 `z`）的服主进服自动豁免黑名单拦截。
   - 提供完整的 `!blmenu` 可视化菜单（在线选人拉黑、查看与一键解除已屏蔽名单）。

## 安装方法

1. **数据库准备**：在 `addons/sourcemod/configs/databases.cfg` 中确认存在 `l4dstats` 配置段（或通过 `sm_bl_db_section` 指定其他 MySQL / SQLite 配置段，参考 `databases.cfg.example`）。
2. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-36-blacklist.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-36-blacklist.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. **加载生效**：重启服务器或执行 `sm plugins load l4d2_blacklist`（首次连接数据库将自动初始化 `player_blocks` 表）。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `l4d2_blacklist.sp`） |
| --- | --- | --- |
| `sm_bl_enable` | `"1"` | 启用或禁用黑名单隔离系统（`1` 开启 / `0` 关闭） |
| `sm_bl_db_section` | `"l4dstats"` | `databases.cfg` 中使用的数据库配置区块名称 |
| `sm_bl_table` | `"player_blocks"` | 存储玩家拉黑关系的数据库表名 |
| `sm_bl_limit_user` | `"3"` | 普通玩家最大可屏蔽人数上限 |
| `sm_bl_limit_admin` | `"10"` | 享有管理员配额玩家的最大可屏蔽人数上限 |
| `sm_bl_admin_flag` | `"b"` | 享受 `sm_bl_limit_admin` 高配额所需的管理员权限标志（留空关闭） |
| `sm_bl_immune_flag` | `"z"` | 进服豁免屏蔽拦截的管理员权限标志（默认 `z` 服主免疫；留空关闭） |
| `sm_bl_mutual` | `"1"` | 双向不共存开关（`1` = 加入者若拉黑了在场玩家同样禁止进入） |
| `sm_bl_consider_teams` | `"0"` | 队伍过滤开关（`1` = 仅当在场冲突方位于生还者/感染者队伍 `2/3` 时拦截；`0` = 含旁观全服检查） |
| `sm_bl_quiet` | `"1"` | 静默拦截开关（`1` = 拦截入服时不向在场玩家广播提示；`0` = 提示触发者） |
| `sm_bl_expose_blocker` | `"0"` | 踢出提示中是否显示具体屏蔽者信息（`0` 保护隐私不显示 / `1` 显示） |
| `sm_bl_use_i18n_kick` | `"1"` | 踢出消息优先使用 `l4d2_blocklist.phrases.txt` 多语言短语（`0` 则使用 `sm_bl_kick_msg`） |
| `sm_bl_kick_msg` | `"这个服务器有人屏蔽了你，无法进入。"` | 当 `sm_bl_use_i18n_kick 0` 时使用的自定义踢出文本 |
| `sm_bl_log` | `"1"` | 是否记录拉黑/解封与入服拦截日志（`1` 开启 / `0` 关闭） |
| `sm_bl_log_file` | `"l4d2_blocklist.log"` | 日志文件名（输出于 `addons/sourcemod/logs/` 下） |
| `sm_blmenu` (`!blmenu`) | 玩家指令 | 打开可视化黑名单管理菜单（添加屏蔽 / 查看列表 / 解除屏蔽） |
| `sm_block` (`!block`) | 玩家指令 | 命令行屏蔽玩家：`sm_block <#userid\|steam64\|名字>` |
| `sm_unblock` (`!unblock`) | 玩家指令 | 命令行解除屏蔽：`sm_unblock <#userid\|steam64\|名字>` |
| `sm_blocklist` (`!blocklist`) | 玩家指令 | 查看自己（或管理员指定目标）当前的屏蔽列表 |
| `sm_blocklimit` (`!blocklimit`) | 玩家指令 | 查看当前已用屏蔽名额与个人上限 |
