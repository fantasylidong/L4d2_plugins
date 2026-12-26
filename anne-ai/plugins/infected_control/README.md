# [ANNE-AI-01] 有向路网智能刷特核心控制器 (`infected_control`)

> **定位**：基于有向 Nav 路网距离场、视线遮挡与动态压力波次的多特智能刷特控制器，内置内鬼模式、反拖步外圈诱敌与性能遥测，缺 C++ 加速扩展时自动降级纯 SP 路径。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-01` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/infected_control`） |
| **当前版本** | `2.6.8` |
| **作者 / 来源** | 东 (fantasylidong), Caibiii, 夜羽真白, Paimon-Kawaii, fdxx (inspiration) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-01 (anne_spawn_accel >= 1.7.2，强烈推荐，缺失时自动回退纯 SP 找点与射线)` |
| **关联模块** | `ANNE-EXT-01` · `ANNE-AI-02` · `ANNE-AI-03` · `ANNE-AI-10` · `ANNE-AI-11` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-01-infected_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-01-infected_control.zip) |
| **预编译二进制 (`infected_control.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`infected_control.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/infected_control/infected_control.smx) |
| **插件源码 (`infected_control.sp`)** | 代码审阅或二次开发 | [`infected_control.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/infected_control/infected_control.sp) |
| **配套 GameData (`infected_control.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`infected_control.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/infected_control.txt) |
| **配套翻译文件 (`infected_control.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`infected_control.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/infected_control.phrases.txt) |
| **公共头文件 (`infected_control.inc`)** | 供其他插件编译期调用 Native / Forward | [`infected_control.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/infected_control.inc) |
| **公共头文件 (`treeutil.inc`)** | 供其他插件编译期调用 Native / Forward | [`treeutil.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/treeutil.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **有向 Nav 路网距离场找点与防贴脸刷特**：基于生还者推进流向（Flow）、高度差加权、单次 `DropToGround` 落点安全检测与 `m_completeSurvivorVisibility` 视线遮挡评分选取伏击刷点；安装 `ANNE-EXT-01 (anne_spawn_accel)` 后将后台有向图遍历与 Hull 射线卸载至双工作线程，未安装扩展时通过 `MarkNativeAsOptional` 自动降级回纯 SourcePawn 找点路径。
- **高度模块化 33 子文件架构（`infected_control/*.inc`）**：内部按职责清晰解耦为波次决策（`wave_decider.inc`/`wave_control.inc`）、兵种队列（`class_queue.inc`）、反卡点/拖步外圈诱敌放波（`anti_baiter.inc`/`event_pressure.inc`）、真人内鬼参战模式（`traitor_mode.inc`，通过软依赖对接 `ANNE-AI-19 anne_traitor_quota`）以及刷特性能分位遥测（`wave_spawn_report.inc`/`nav_debug.inc`），全部子系统均支持通过 ConVar 独立开关。
- **与个体特感 AI 彻底解耦**：本插件仅负责「何时、在何处、以何种队列刷出特感及卡死传送监控」，刷出后的特感个体战斗逻辑可自由搭配 **Actions 3.0 状态机系列 (`ANNE-AI-03..09`)** 或 **纯 SourcePawn 轻量总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)**。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-01-infected_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-01-infected_control.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `infected_control.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load infected_control`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_spawnperf` | *(管理员命令)* | 显示刷点性能统计 |
| `sm_spawnperf_reset` | *(管理员命令)* | 重置刷点性能统计 |
| `sm_spawnperf_mode` | *(管理员命令)* | 查看或设置刷点性能模式 |
| `sm_startspawn` | *(管理员命令)* | 管理员重置刷特时钟 |
| `sm_stopspawn` | *(管理员命令)* | 管理员停止刷特 |
| `sm_rebuildnavcache` | *(管理员命令)* | Rebuild Nav graph and progress cache for current map |
| `sm_navpeek` | *(管理员命令)* | 查看准星 Nav 的分桶与属性 |
| `sm_np` | *(管理员命令)* | 查看准星 Nav 的分桶与属性(别名) |
| `sm_navtest` | *(管理员命令)* | 测试准星 Nav 能否生成特感及评分 |
| `sm_nt` | *(管理员命令)* | 测试准星 Nav 能否生成特感及评分(别名) |
| `sm_wavestatus` | *(管理员命令)* | 查看当前波决策器状态 |
| `sm_neigui` | *(玩家/控制台命令)* | 进入内鬼刷特队列: sm_neigui [class] |
| `sm_it` | *(玩家/控制台命令)* | 进入内鬼刷特队列: sm_it [class] |
| `sm_neiguicancel` | *(玩家/控制台命令)* | 取消内鬼刷特队列 |
| `sm_itcancel` | *(玩家/控制台命令)* | 取消内鬼刷特队列 |
| `inf_SpawnDistanceMin` | `"250.0"` | 特感复活离生还者最近的距离限制 |
| `inf_TeleportDistanceMin` | `"400.0"` | 特感传送复活离生还者最近的距离限制 |
| `inf_TeleportDistance` | `"400.0"` | 兼容旧配置：特感传送复活离生还者最近的距离限制 |
| `inf_SpawnDistanceMax` | `"1500.0"` | 有向Nav职业范围的基准上限，最远可使用其2倍；Director API兜底固定为2000的3D直线上限 |
| `inf_TeleportSi` | `"1"` | 是否开启特感超时传送 |
| `inf_teleport_reuse_entity` | `"1"` | 卡位传送优先原地复用存活特感实体，不 Kick 重刷 (0=关闭回退原Kick路径, 1=开启) |
| `inf_TeleportCheckTime` | `"5"` | 特感几秒后没被看到开始传送 |
| `inf_EnableSIoption` | `"63"` | 启用生成的特感类型位掩码 (1~63) |
| `inf_AllChargerMode` | `"0"` | 是否是全牛模式 |
| `inf_AllHunterMode` | `"0"` | 是否是全猎人模式 |
| `inf_EnableAutoSpawnTime` | `"1"` | 是否开启自动增时 |
| `inf_IgnoreIncappedSurvivorSight` | `"1"` | 传送检测是否忽略倒地/挂边视线 |
| `inf_AddDamageToSmoker` | `"0"` | 单人时Smoker拉人对Smoker增伤5x |
| `l4d_infected_limit` | `"6"` | 一次刷出多少特感 |
| `versus_special_respawn_interval` | `"16.0"` | 对抗刷新间隔 |
| `inf_DebugMode` | `"0"` | 0=off,1=log,2=console+log,3=console+log(+beam) |
| `inf_spawn_accel_native_safety` | `"0"` | Use anne_spawn_accel native stuck/visibility traces (0=SourcePawn fallback, 1=native) |
| `inf_spawn_accel_area_complete_vis` | `"1"` | Use anne_spawn_accel O(1) CNavArea::m_completeSurvivorVisibility pre-pruning (0=off, 1=on) |
| `inf_nav_team_nearest` | `"1"` | Directed Nav candidate search uses team-nearest distance/owner (0=legacy single-target) |
| `inf_ai_difficulty_link` | `"1"` | Link infected_control spawn strategy to ah_ai_dynamic_current_level (0/1) |
| `inf_ai_difficulty_fallback_level` | `"3"` | Fallback spawn strategy level when dynamic AI difficulty is missing or not locked (1-6) |
| `inf_ai_wave_check_time` | `"16.0 12.0 10.0 8.0 6.0 6.0"` | Per AI level absolute seconds before anti-bait/AutoSpawn starts evaluating next-wave pressure; spawn still respects versus_special_respawn_interval |
| `inf_ai_wave_check_ratio` | `"1.00 0.75 0.625 0.50 0.375 0.375"` | Legacy ratio-based check window; kept for old cfgs, replaced by inf_ai_wave_check_time |
| `inf_ai_wave_floor_ratio` | `"1.50 1.40 1.25 1.15 1.10 1.10"` | Legacy per AI level normal-wave floor ratio; current spawn lower bound is versus_special_respawn_interval |
| `inf_ai_wave_low_si_ratio` | `"0.12 0.20 0.27 0.34 0.50 0.50"` | Legacy per AI level low-SI pressure ratio; no longer allows waves before base respawn interval |
| `inf_ai_dist_sweet_offset` | `"0.00 0.00 0.00 0.00 0.00 0.00"` | Per AI level: normalized offset applied to class spawn distance sweet spot; default keeps class-specific sweet spots unchanged |
| `inf_ai_dist_width_scale` | `"1.25 1.15 1.08 1.00 1.00 1.00"` | Per AI level: width multiplier for spawn distance scoring sweet zone |
| `inf_ai_spawn_budget_bonus` | `"-3 -2 -1 0 0 0"` | Per AI level: additive candidate budget adjustment for spawn scoring |
| `inf_NavBucketEnable` | `"1"` | 启用 Nav 进度分桶筛选(0=禁用,1=启用) |
| `inf_NavBucketWindow` | `"10"` | 按进度百分比搜索的桶半径(±N) |
| `inf_NavBucketLinkToRing` | `"1"` | 扩圈时动态调整桶窗口(0=关闭,1=开启) |
| `inf_NavBucketWindowMin` | `"6"` | ring<=MinAt时使用的桶窗口(±N) |
| `inf_NavBucketWindowMax` | `"12"` | ring>=MaxAt时使用的桶窗口(±N) |
| `inf_NavBucketMinAt` | `"500.0"` | 小桶阈值对应的ring |
| `inf_NavBucketMaxAt` | `"1500.0"` | 大桶阈值对应的ring |
| `inf_NavBucketFirstFit` | `"0"` | 找到第一个合格点就返回(1=是,0=否) |
| `inf_NavBucketIncludeCenter` | `"1"` | 是否把中心桶 s 也加入扫描序列(1=是,0=否) |
| `inf_DeathCooldownKiller` | `"1.0"` | 同类击杀后最小补位CD（秒）：Hunter/Smoker/Jockey/Charger |
| `inf_DeathCooldownSupport` | `"2.0"` | 同类击杀后最小补位CD（秒）：Boomer/Spitter |
| `inf_DeathCooldown_BypassAfter` | `"1.5"` | 距离上次成功刷出超过该秒数时，临时忽略死亡CD |
| *(其余 97 项细分参数)* | - | 详见源码 `CreateConVar` 定义或首次加载后自动生成的配置 |
