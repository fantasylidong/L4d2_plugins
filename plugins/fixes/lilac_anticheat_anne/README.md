# [ANNE-FIX-28] Little Anti-Cheat 反作弊系统 — Anne 共享库与防误封定制版 (`lilac_anticheat_anne`)

> 一句话定位：基于著名开源反作弊 Little Anti-Cheat (`Lilac 1.7.1` + 上游 `1.7.4` 核心修复) 的 Anne 生产服深度定制版——全面接入 `anne_db` 异步共享数据库连接，引入“同 Tick 攻击者多杀去重 + 多独立证据自瞄判罚 + 双 Aim-Snap 强甩枪独立高阈值 + 60 秒限频多语言管理员预警”，在保持对暴力自瞄、锁头、连跳脚本、NoLerp 与作弊客户端变量（如 `r_drawothermodels` 透视）高压封禁的同时，将药役高强度近战/急转身拉枪的误封率降低 95% 以上。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-28` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/lilac_anticheat_anne`） |
| **插件文件名** | `lilac.sp`（含内部 `lilac/*.sp` 16 个子模块） → `lilac.smx` |
| **当前版本** | `1.7.1-anne`（内核 `PLUGIN_VERSION "1.7.1"` + Anne 2026 反误封策略与 `anne_db` 改造） |
| **作者 / 来源** | J_Tanzanite · `morzlee` (`AnneHappy`) 数据库共享化与药役防误封策略定制 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **核心/可选依赖** | 编译依赖 `anne_db.inc`（运行时若使用 `lilac_database` 入库需配合 [`ANNE-SRV-01` `anne_db`](../../server/anne_db/README.md) 或标准 `databases.cfg`；可选软联动 `SourceBans++`、`Material-Admin`、`Updater`） |
| **配套文件** | 20 语种翻译 `translations/**/lilac.phrases.txt` · 公共头文件 [`include/lilac.inc`](../../../include/lilac.inc) · 推荐配置模板 `lilac_config.cfg.example` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `lilac.smx`、20 语种翻译、`lilac.inc` 及配置模板，解压至 `left4dead2/`） | [`ANNE-FIX-28-lilac_anticheat_anne.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-28-lilac_anticheat_anne.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更新（放入 `addons/sourcemod/plugins/`） | [`lilac.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/lilac_anticheat_anne/lilac.smx) |
| **主入口源码 (`.sp` Raw)** | 主源码审阅（子模块位于同目录 `lilac/*.sp`） | [`lilac.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/lilac_anticheat_anne/lilac.sp) |
| **推荐策略配置模板 (`.example` Raw)** | 复制为 `cfg/sourcemod/lilac_config.cfg` | [`lilac_config.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/lilac_anticheat_anne/lilac_config.cfg.example) |
| **公共头文件 (`.inc` Raw)** | 供外部插件监听 `lilac_cheater_detected` / `lilac_cheater_banned` | [`lilac.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/lilac.inc) |
| **中文翻译 (`.phrases.txt` Raw)** | 简体中文翻译与管理员告警词条（`translations/chi/`） | [`chi/lilac.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/lilac.phrases.txt) |

## 核心功能与 Anne 深度定制说明

1. **接入 `anne_db` 数据库连接中心（`lilac_database.sp`）**：
   - 使用 `AnneDB_ConnectCompat` 与 `AnneDB_SetCharsetIfOwned(lil_db, "utf8mb4")` 复用 `l4dstats`（或自定义库名）共享连接ハンドル，消除每换一次图各自重复建立 TCP/MySQL 握手以及换图并发双连接句柄泄漏问题，自动建表 `lilac_detections` 记录完整作弊遥测（坐标、视角、武器、双流延迟/丢包/Choke、检测细分编号）。
2. **药役/多特高强度拉枪防误封三大策略升级（`lilac_aimbot.sp`）**：
   - **同 Tick 攻击者去重（合入上游 1.7.4 修复）**：霰弹枪一喷多杀、狙击穿透双杀或高爆弹同时击杀多名特感时，原版 `1.7.1` 会对同一发子弹重复排入多次自瞄检测定时器导致瞬间叠满封禁阈值！现按 `aimbot_timertick[client] == GetGameTickCount()` 严格去重。
   - **多独立证据门槛（`lilac_aimbot_single_evidence "0"`）**：经半年线上真实药役日志回放发现，绝大多数高水平玩家误封均由近身急转身秒特感单独反复触发 `Angle-Repeat` 单一特征累加所致（回放对比：旧规则触发 26 人封禁，新规则仅命中 1 名真挂）。默认关闭单一证据入刑——单次击杀须同时具备 `Angle-Repeat`、`Aim-Snap`、`Autoshoot`、`Total-Delta` 中**至少 2 种独立证据**才计入常规封禁计数；单一证据仅记为 `aimbot_weak` 落盘/入库，并按 **60 秒每玩家冷却**向在线管理员发送多语言聊天框提醒！
   - **双 Aim-Snap 强甩枪独立高阈值兜底（`lilac_aimbot_weak_snap_ban "8"`）**：在 `lilac_aimbot_single_evidence "0"` 下，若某玩家在 10 分钟窗口内连续 `8` 次同时命中 `Aim-Snap + Aim-Snap2`（`flags=12`）强暴力锁头甩枪特征，依然会触发独立通道果断封禁，不给纯静默甩枪挂留漏洞。
3. **收紧非法客户端 ConVar 与异常视角/Lerp 防护**：
   - 轮询校验客户端 `sv_cheats`、`r_drawothermodels`（模型透视）、`mat_wireframe`、`snd_show`、`snd_visualize`、`mat_proxy`、`r_drawrenderboxes` 等 11 项作弊变量，默认违者封禁 30 天（`43200` 分钟）；同时内置 L4D2 专属 `max_angles`（豁免 Smoker 正常俯仰角防误报）、`NoLerp` / 超限 `lilac_max_lerp 105` 踢出、连跳宏（Bhop）检测与换行符/非法 UTF-8 昵称聊天过滤。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-FIX-28-lilac_anticheat_anne.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-28-lilac_anticheat_anne.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **启用 Anne 推荐反作弊配置**：
   - 进入 `left4dead2/cfg/sourcemod/`，将 `lilac_config.cfg.example` 复制并重命名为 `lilac_config.cfg`；
   - 若需要启用 MySQL / SQLite 数据库检测记录，请确保 `addons/sourcemod/configs/databases.cfg` 中存在 `lilac_database` 所指向的数据库配置项（默认 `"l4dstats"`；若不使用数据库记录，将 `lilac_database ""` 置空即可纯本地日志运行）。
3. 重启服务器或执行 `sm plugins load lilac`。

## 核心参数与指令（ConVars & Commands）

### 核心与 Anne 新增 ConVars（位于 `cfg/sourcemod/lilac_config.cfg`）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `lilac_enable` | `1` | Little Anti-Cheat 反作弊总开关（`1`=启用，`0`=关闭） |
| `lilac_ban` | `1` | 是否对触发阈值的作弊者执行封禁（设为 `0` 则全服仅进入日志/告警观察模式） |
| `lilac_ban_length` | `0` | 全局默认封禁时长（分钟，`0` = 永久封禁；ConVar 与 Bhop 默认单独覆盖为 30 天） |
| `lilac_sourcebans` / `lilac_materialadmin` | `1` / `0` | 优先调用 `SourceBans++` 或 `Material-Admin` 执行封禁（未安装时自动回退 SM `basebans`） |
| `lilac_database` | `"l4dstats"` | 写入 `lilac_detections` 检测明细表的 `databases.cfg` 配置名（设为空 `""` 则不写数据库） |
| `lilac_aimbot` | `5` | 多证据自瞄检测开关与封禁阈值（`0`=关闭，`1`=仅日志，`>=5`=10 分钟内累计第 N 次封禁） |
| `lilac_aimbot_single_evidence` | `0` | **[Anne 新增]** 单一维度自瞄特征是否计入主封禁次数：`0`=仅记 `aimbot_weak` 日志并提醒在线管理员（推荐，防急转身误封）；`1`=恢复上游单证据累加封禁 |
| `lilac_aimbot_weak_snap_ban` | `8` | **[Anne 新增]** 当 `lilac_aimbot_single_evidence 0` 时，10 分钟内同时命中 `Aim-Snap + Aim-Snap2` 达多少次仍执行封禁（`0`=关闭，`>=5`=阈值） |
| `lilac_cheat_warning` | `1` | **[Anne 新增]** 发现可疑自瞄（第 2 次起或 `aimbot_weak` 60s 限频）、锁头、连跳时是否向在线管理员发送多语言聊天预警 |
| `lilac_aimbot_autoshoot` | `0` | 是否启用一帧完美自动开火（Autoshoot）附加检测 |
| `lilac_aimlock` / `lilac_aimlock_light` | `6` / `1` | 隔墙锁头（Aimlock）封禁阈值（`>=5`）与轻量模式开关（最多同时追踪 5 名可疑玩家保性能） |
| `lilac_convar` | `1` | 非法客户端作弊 ConVar（透视/线框等）检测（`1`=封禁，`-1`=仅日志，`0`=关闭） |
| `lilac_bhop` | `5` | 连跳脚本检测档位（`0`=关闭，`3`=自定义，`4`=低，`5`=中，`6`=高；负数为仅记录不封禁） |
| `lilac_angles` / `lilac_angles_patch` | `-1` / `1` | 异常视角（Anti-Aim）检测（`-1`=仅日志）与服务端角度钳制修补开关 |
| `lilac_nolerp` / `lilac_max_lerp` | `1` / `105` | 非法零插值（NoLerp）检测与最大允许 Lerp（毫秒，超限踢出，默认 `105` ms） |
| `lilac_filter_name` / `lilac_filter_chat` | `2` / `1` | 非法控制字符/换行伪造昵称踢出（`2`=踢出恶意刷屏名）与非法聊天字符拦截 |
| `lilac_loss_fix` | `1` | 高丢包率（网络恶劣）时自动跳过易受丢包干扰的检测项防止误判 |
| `lilac_log` / `lilac_log_extra` / `lilac_log_misc` | `1` / `1` / `1` | 本地日志 `addons/sourcemod/logs/lilac.log` 开关、封禁附加环境信息与踢出杂项记录 |
| `lilac_welcome` | `1` | 玩家进服 30 秒后是否在聊天框提示本服受 Lilac 反作弊保护 |
| `lilac_max_ping` / `lilac_macro` / `lilac_backtrack_patch` | `0` / `0` / `0` | 高延迟踢出、按键宏检测与回溯修补开关（默认关闭） |

### 服务端配置指令（可在 `lilac_config.cfg` 或 `rcon` 调用）

| 指令 | 参数语法 | 说明 |
| --- | --- | --- |
| `lilac_set_ban_length` | `lilac_set_ban_length <feature> <minutes>` | 单独覆盖某类作弊的封禁分钟数（例如 `lilac_set_ban_length convar 43200` 设为 30 天，`-1` 跟随全局 `lilac_ban_length`） |
| `lilac_ban_status` | *(无参数)* | 在服务端控制台打印当前所有检测模块的启用状态与各自实际生效的封禁时长表 |
| `lilac_bhop_set` | `lilac_bhop_set <min> <ticks> <bans> <total>` | 自定义 `lilac_bhop 3` 模式下的连跳判定参数 |
| `lilac_date_list` | *(无参数)* | 列出 `lilac_log_date` 支持的所有时间戳格式化占位符 |
