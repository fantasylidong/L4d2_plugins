# [ANNE-SRV-37] 高峰期与低人数自动卸载单人/特殊模式控制器 (`player_count_unload_mode`)

> **定位**：面向多服务器集群的资源调度守卫：支持按固定晚高峰时段或**跨服共享数据库活跃服务器占比**智能判定高峰期，在服务器紧缺或低人数占服时自动执行 `sm_resetmatch` 卸载单人/特殊竞技模式（管理员在场自动豁免）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-37` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/player_count_unload_mode`） |
| **当前版本** | `1.1.3`（源码构建标识 `1.1.3-2026/07/30`） |
| **作者 / 来源** | `morzlee` · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `SteamWorks`（用于自动探测服务器真实公网 IP 写入集群状态表） |
| **可选协同依赖** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md)（`peak_mode=1` 跨服状态同步推荐搭配） · [`ANNE-SRV-43` (`confoglcompmod`)](../confoglcompmod/README.md)（响应 `sm_resetmatch` 卸载模式） |
| **关联模块** | [`ANNE-SRV-01` (`anne_db`)](../anne_db/README.md) · [`ANNE-SRV-42` (`confogl_autoloader`)](../confogl_autoloader/README.md) · [`ANNE-SRV-43` (`confoglcompmod`)](../confoglcompmod/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、建表 SQL、数据库模板与 6 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-37-player_count_unload_mode.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-37-player_count_unload_mode.zip) |
| **预编译二进制 (`l4d_player_count_unload_mode.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_player_count_unload_mode.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/player_count_unload_mode/l4d_player_count_unload_mode.smx) |
| **插件源码 (`l4d_player_count_unload_mode.sp`)** | 代码审阅或二次开发 | [`l4d_player_count_unload_mode.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/player_count_unload_mode/l4d_player_count_unload_mode.sp) |
| **建表脚本 (`dynamic_ai_and_server_status.sql`)** | `l4d_server_status` 与高峰状态共享表结构 | [`dynamic_ai_and_server_status.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/dynamic_ai_and_server_status.sql) |
| **多语言翻译 (`l4d_player_count_unload_mode.phrases.txt`)** | 基础翻译文件（完整 `chi/zho/jp/ko/vi` 多语种见 `.zip` 包） | [`l4d_player_count_unload_mode.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d_player_count_unload_mode.phrases.txt) |

## 核心功能与集群调度机制

1. **双模式高峰期判定引擎（`peak_mode 0 / 1`）**：
   - **本地时段模式 (`peak_mode = 0`)**：按 `l4d_player_count_unload_mode_time` 配置的 24 小时制多时间段（如 `"18:00~22:59"`，自带跨时区 `%z` / UTC 偏移回退修正）判定高峰期。
   - **跨服数据库实时负载模式 (`peak_mode = 1`)**：每台服务器定时（及人数变化防抖时）通过 `anne_db` 向共享表 `l4d_server_status` 上报在线真人数量、公网 IP/端口与地图状态；当集群内“有人服务器数 / 最近活跃总服务器数”达到 `peak_ratio`（默认 `70%`）时自动触发全集群高峰期保护，并通过 `l4d_peak_state` 维持 `peak_hold_time`（默认 `3600s`）防抖窗口。
2. **分层服务器资源保护策略**：
   - 优质主力线路服务器全天优先保障多人团队对局；高峰期触发期间，普通服务器若被切换为 `survivor_limit + z_max_player_zombies <= _count`（如 1 人单通 `Alone` / `1vHT` 模式），将在地图载入宽限期后向玩家提示原因并自动执行 `sm_resetmatch` 恢复多人默认配置。
3. **管理员在场豁免与实时诊断**：
   - 只要场内存在具备 `_flag`（默认 `b`）权限的管理员，即自动豁免强制卸载，方便管理员组织内战或测试。
   - 提供 `sm_peakstatus` 指令，随时查看当前集群活跃服计数、高峰锁定倒计时与本服识别 ID。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-37-player_count_unload_mode.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-37-player_count_unload_mode.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **数据库或单机选择**：
   - 若为多服集群：在 `databases.cfg` 配置 `l4dstats` MySQL 连接并导入 `sql/dynamic_ai_and_server_status.sql`，保持默认 `_peak_mode "1"`。
   - 若为单台独立服务器无数据库：在 `cfg/sourcemod/` 中设置 `l4d_player_count_unload_mode_peak_mode "0"` 即可按本地时间段运行。
3. **加载生效**：重启服务器或执行 `sm plugins load l4d_player_count_unload_mode`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `l4d_player_count_unload_mode.sp`） |
| --- | --- | --- |
| `l4d_player_count_unload_mode_enable` | `"1"` | 插件总开关（`0` 关闭 / `1` 开启） |
| `l4d_player_count_unload_mode_peak_mode` | `"1"` | 高峰期判定方式：`0` = 按 `_time` 本地时间段；`1` = 按共享数据库跨服活跃占比 |
| `l4d_player_count_unload_mode_time` | `"18:00~22:59"` | `peak_mode=0` 时生效的 24 小时制限制时段（支持逗号分隔多时段） |
| `l4d_player_count_unload_mode_count` | `"3"` | 当 `survivor_limit + 特感玩家上限 <= 该值` 时判定为低槽位/单人模式并触发卸载 |
| `l4d_player_count_unload_mode_flag` | `"b"` | 拥有该权限标志的管理员在场时豁免强制卸载模式 |
| `l4d_player_count_unload_mode_delay` | `"60.0"` | 地图载入后延迟多少秒才开始执行人数与模式卸载检测 |
| `l4d_player_count_unload_mode_peak_ratio` | `"0.70"` | `peak_mode=1` 时，`有人服务器数 / 有效服务器总数 >= 该比例` 即进入高峰期 |
| `l4d_player_count_unload_mode_peak_hold_time` | `"3600"` | `peak_mode=1` 时进入高峰期后的最短持续保持秒数（`0` = 不保持） |
| `l4d_player_count_unload_mode_db_config` | `"l4dstats"` | `peak_mode=1` 使用的 `databases.cfg` 配置段名称 |
| `l4d_player_count_unload_mode_status_table` | `"l4d_server_status"` | `peak_mode=1` 读写集群服务器实时状态的表名 |
| `l4d_player_count_unload_mode_status_interval` | `"180.0"` | 本服状态心跳写入间隔（秒；人数发生变动时会自动防抖立即刷新） |
| `l4d_player_count_unload_mode_status_max_age` | `"540"` | 统计集群有效总服数时仅纳入最近多少秒内有心跳的服务器（建议为 `status_interval` 的 3 倍） |
| `l4d_player_count_unload_mode_server_id` | `""` | 本服唯一标识（留空时自动从 `hostname` 提取 `#编号` 或回退 `hostname:hostport`） |
| `l4d_player_count_unload_mode_server_ip` | `""` | 写入状态表的公网 IP/域名（留空时通过 `SteamWorks` / `net_public_adr` 自动获取公网地址） |
| `l4d_player_count_unload_mode_server_port` | `"0"` | 写入状态表的外网端口（`0` = 自动读取 `hostport`） |
| `l4d_player_count_unload_mode_server_utc_offset` | `"480"` | 当系统 `FormatTime("%z")` 不可用时的本地时区相对 UTC 分钟偏移回退值（`480` = UTC+8） |
| `sm_peakstatus` (`!peakstatus`) | 管理员指令 | 查看本服当前的高峰期判定状态、集群活跃比例与剩余保持时间 |
