# [ANNE-AI-03] Anne 3.0 Tank 智能状态机（打铁 / 躲火 / 投石 / 追击） (`ai_tank3`)

> **定位**：基于 Actions 状态机与 anne_nextbot 路径快照的第三代 Tank AI：支持原生反射躲火/躲集火、主动寻找并击打场景铁器（AnneTankHitProp）、抛物线预判投石与连跳追击。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-03` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_tank3`） |
| **当前版本** | `2.4.1` |
| **作者 / 来源** | 夜羽真白, AnneHappy (morzlee) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2，需开启 INCLUDE_ACTIONS_CONSTRUCTOR)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1，原生 PathFollower 快照与跳跃射线)`、`ANNE-EXT-03 (anne_spawn_accel >= 1.7.2，打铁顺路路网评估)` |
| **关联模块** | `ANNE-EXT-02` · `ANNE-EXT-03` · `ANNE-EXT-04` · `ANNE-AI-02` · `ANNE-AI-12` · `ANNE-AI-20` · `ANNE-AI-21` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-03-ai_tank3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-03-ai_tank3.zip) |
| **预编译二进制 (`ai_tank3.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_tank3.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_tank3/ai_tank3.smx) |
| **插件源码 (`ai_tank3.sp`)** | 代码审阅或二次开发 | [`ai_tank3.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_tank3/ai_tank3.sp) |
| **配套 GameData (`l4d2_ai_tank3.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_ai_tank3.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ai_tank3.txt) |
| **配套 GameData (`anne_ai_tank_actions.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`anne_ai_tank_actions.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_ai_tank_actions.txt) |
| **公共头文件 (`treeutil.inc`)** | 供其他插件编译期调用 Native / Forward | [`treeutil.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/treeutil.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 NextBot/Actions 状态机特感 AI 系列**（需搭配 [`ANNE-EXT-04 actions_anne`](../../../extensions/actions_anne/README.md)，推荐同装 [`ANNE-EXT-02 anne_nextbot`](../../../extensions/anne_nextbot/README.md)）；若服务器不安装自定义 C++ `actions` 扩展，请改选 `ANNE-AI-19..27` 轻量纯 SourcePawn 系列（**同一兵种切勿 3.0 与 2.0 同时加载**）。

- **9 子模块精细架构（`ai_tank3/*.inc`）**：拆分为 `actions_reflex.inc`（原生 Behavior Action 躲火与集火规避反射）、`hit_prop.inc`（`AnneTankHitProp` 主动检索物理汽车/叉车/树干并计算击打角度状态机，可通过 ConVar 独立开关）、`overhead.inc`（高抛越障投石解算）、`movement.inc`（路径前瞻连跳与转向加速）、`combat.inc`、`path.inc`、`target.inc`、`command.inc` 与 `setup.inc`。
- **C++ 扩展算力协同**：接入 `ANNE-EXT-02 (anne_nextbot)` 的唯一 `PathFollower::Update` 快照 Broker 与 `ANNE-EXT-03 (anne_spawn_accel)` 的路网可达距离判定，消除多插件重复挂 `PathFollower` Detour 引发的崩溃与主线程射线尖峰。
- **版本选型提示**：本插件属于 **Anne 3.0 主力版**（需安装 `ANNE-EXT-04 actions_anne` 扩展）；若服务器不便安装自定义 C++ `actions` 扩展，请改用同目录下的纯 SourcePawn 轻量版 [`ANNE-AI-20 ai_tank_2`](../ai_tank_2/README.md) 或 [`ANNE-AI-21 ai_tank_classic`](../ai_tank_classic/README.md)（三者择一加载，勿同时启用）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-03-ai_tank3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-03-ai_tank3.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_tank3.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_tank3`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_tank3_enable` | `"1"` | 是否启用插件, 0=禁用, 1=启用 |
| `ai_tank_bhop` | `"1"` | 是否允许坦克连跳 |
| `ai_Tank_StopDistance` | `"135"` | 停止连跳的最小距离 |
| `ai_tank3_bhop_max_dist` | `"9999"` | 开始连跳的最大距离 |
| `ai_tank3_bhop_min_speed` | `"200"` | 连跳的最小速度 |
| `ai_tank3_bhop_max_speed` | `"1000"` | 连跳的最大速度 |
| `ai_tank3_bhop_impulse` | `"60"` | 连跳的加速度（落地后紧接着再起跳时追加，从跑动直接起跳的第一跳按 ai_tank3_bhop_first_hop_ratio 折算） |
| `ai_tank3_bhop_first_hop_ratio` | `"1.0"` | 从跑动直接起跳的第一跳可拿到的加速度比例，0.0=不加速只改方向，1.0=与落地跳相同（旧行为） |
| `ai_tank3_bhop_no_vision` | `"1"` | 无视野是否允许连跳 |
| `_ai_tank3_bhop_nvis_maxang` | `"75.0"` | 无视野时速度向量与视角前向向量阈值（度） |
| `ai_tank3_path_lookahead_maxdepth` | `"10"` | 沿路径连跳时向前搜索 PathSegment 的最大深度 |
| `_ai_tank3_direct_chase_max_angle` | `"45.0"` | 有视野时，路径前瞻方向与目标方向的夹角不超过该值才朝目标预测点直追，否则沿路径连跳（度） |
| `ai_tank3_bhop_strafe_angle` | `"15.0"` | 远距离安全直追时逐跳左右交替的偏角，0=关闭（度） |
| `ai_tank3_bhop_strafe_min_dist` | `"600.0"` | 距离目标超过该值才主动左右连跳 |
| `ai_tank3_bhop_reverse_hop` | `"1"` | 直追时目标跑到身后（速度方向与目标方向夹角超过空中修正上限）落地改为掉头跳：对准目标、按跑速起跳、不给加速度；0=旧行为，叠加推速会顺着原方向继续跳 |
| `ai_tank3_bhop_reverse_brake` | `"1500"` | 直追起的这一跳目标跑到身后时，空中每秒减掉的水平速度（单位/秒²），最多减到跑速，落地再掉头；0=不刹车 |
| `ai_tank3_airvec_modify_degree` | `"45.0"` | 追人时空速方向与目标方向角 >=此值 开始修正；路径跟随固定从1度开始 |
| `ai_tank3_airvec_modify_degree_max` | `"135.0"` | 角度 >此值 不再修正，实际最大89度 |
| `ai_tank3_airvec_modify_interval` | `"0.3"` | 空中转向平滑响应时间(秒)，每0.05秒检查一次 |
| `ai_tank3_throw_min_dist` | `"200"` | 普通投石起手的最小距离，范围外另选可见目标，无合适目标不起手；已起手的弹道修正不受此限制，反卡位强制投石除外 |
| `ai_tank3_throw_max_dist` | `"450"` | 普通投石起手的最大距离，范围外另选可见目标，无合适目标不起手；已起手的弹道修正不受此限制，反卡位计划也以此限制射程 |
| `ai_tank3_rock_target_adjust` | `"1"` | 投石选择最近的可视生还者；起手限制距离，出手优先范围内目标，无人符合则允许范围外目标；0=只检查当前追击目标（强制投石计划指定的目标除外） |
| `ai_tank3_back_fist` | `"1"` | 允许通背拳（可拍背后的人） |
| `ai_tank3_back_fist_range` | `"128.0"` | 通背拳距离（-1 使用 tank_swing_range） |
| `ai_tank3_back_fist_max_spd` | `"50.0"` | 通背拳允许的最大移动速度（超过禁用） |
| `ai_tank3_back_fist_window` | `"3.0"` | 通背拳窗口（秒），Tank 爪击命中后开启/刷新 |
| `ai_tank3_punch_lock_vision` | `"1"` | 挥拳时视角锁定目标 |
| `ai_tank3_target_select` | `"1"` | Tank 选目标, 0=排序交给 l4d_target_override/原生（只换掉反头顶卡屏蔽的人）, 1=沿用 target_override 的过滤口径, 但按寻路距离排序并带换目标粘滞 |
| `ai_tank3_target_switch_ratio` | `"0.85"` | 同一层换目标时，新目标得分须不超过当前目标的这个比例（且差值不小于 ai_tank3_target_switch_gain） |
| `ai_tank3_target_switch_gain` | `"75"` | 同一层换目标时，新目标得分至少要比当前目标低这么多（按寻路距离，单位）；应大于估距精度 64，否则估距误差会自己触发换目标 |
| `ai_tank3_head_block_enable` | `"1"` | 是否启用 Tank 反头顶卡逻辑 |
| `ai_tank3_head_block_time` | `"2.0"` | Tank 位于目标脚下的持续时间阈值（秒），路径能经梯子/攀爬走到目标时按 3 倍计算 |
| `ai_tank3_head_block_vertical` | `"80.0"` | 触发头顶卡判定需要的垂直距离（单位） |
| `ai_tank3_head_block_horizontal` | `"65.0"` | 触发头顶卡判定的水平距离上限（单位） |
| `ai_tank3_head_block_ignore_time` | `"10.0"` | 判定恶意卡位后屏蔽该生还者的时间（秒） |
| `ai_tank3_head_block_force_rock_time` | `"20.0"` | 强制投石尝试的最长时间（秒） |
| `ai_tank3_head_block_force_rock_range` | `"250.0"` | 强制投石前 Tank 需要与目标拉开的最小水平距离（单位） |
| `ai_tank3_head_block_force_rock_release_h` | `"400"` | 强制投石期间目标离开多远（水平距离，单位）将立即清除强制状态（<=0 不检测） |
| `ai_tank3_head_block_force_rock_release_v` | `"250"` | 强制投石期间目标离开多远（垂直距离，单位）将立即清除强制状态（<=0 不检测） |
| `ai_tank3_head_block_ride_enable` | `"1"` | 是否把 Tank 正上方的生还者按骑头处理（能命中则上挥，否则原地投石） |
| *(其余 14 项细分参数)* | - | 详见源码 `CreateConVar` 定义或首次加载后自动生成的配置 |
