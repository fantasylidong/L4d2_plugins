# [ANNE-AI-04] Anne 3.0 Charger 多阶段博弈与连跳冲锋状态机 (`ai_charger3`)

> **定位**：基于 Actions 状态机的第三代 Charger AI：包含接近（Approach）、诱骗拉扯（Bait）、锁定预判（Locked）与冲锋微调（Charging）四态状态机及近战博弈防遛机制。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-04` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_charger3`） |
| **当前版本** | `3.0` |
| **作者 / 来源** | 夜羽真白, AnneHappy (morzlee) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1)` |
| **关联模块** | `ANNE-EXT-02` · `ANNE-EXT-04` · `ANNE-AI-02` · `ANNE-AI-22` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-04-ai_charger3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-04-ai_charger3.zip) |
| **预编译二进制 (`ai_charger3.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_charger3.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_charger3/ai_charger3.smx) |
| **插件源码 (`ai_charger3.sp`)** | 代码审阅或二次开发 | [`ai_charger3.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_charger3/ai_charger3.sp) |
| **配套 GameData (`l4d2_ai_charger3.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_ai_charger3.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ai_charger3.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 NextBot/Actions 状态机特感 AI 系列**（需搭配 [`ANNE-EXT-04 actions_anne`](../../../extensions/actions_anne/README.md)，推荐同装 [`ANNE-EXT-02 anne_nextbot`](../../../extensions/anne_nextbot/README.md)）；若服务器不安装自定义 C++ `actions` 扩展，请改选 `ANNE-AI-19..27` 轻量纯 SourcePawn 系列（**同一兵种切勿 3.0 与 2.0 同时加载**）。

- **四阶段显式状态机（`state/*.inc`）**：将 Charger 行为拆解为 `state_approach.inc`（掩体推进与路径连跳）、`state_bait.inc`（准星注视规避与近战博弈晃点）、`state_locked.inc`（目标移速外推锁定与冲锋阻挡预检 `IsChargeBlocked`）和 `state_charging.inc`（空中冲锋与转向修正）。
- **自包含源码结构**：所有配套运动学与视线防抖头文件均随目录打包，单插件独立编译零跨目录私有引用；无 `actions` 扩展环境可选用 [`ANNE-AI-22 ai_charger_2`](../ai_charger_2/README.md)。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-04-ai_charger3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-04-ai_charger3.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_charger3.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_charger3`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_charger3_bhop` | `"1"` | 是否允许 Charger 进行在接近状态时连跳操作, 0=禁止, 1=允许 |
| `ai_charger3_bhop_min_dist` | `"100.0"` | 禁止连跳的最小距离, 小于这个距离转换为博弈状态 |
| `ai_charger3_bhop_max_dist` | `"9999.0"` | 允许连跳的最大距离 |
| `ai_charger3_bhop_direct_dist` | `"400.0"` | Charger 在接近状态中切换到朝目标方向直线连跳的距离阈值 |
| `ai_charger3_bhop_impulse` | `"100.0"` | 连跳的加速度, 落地后紧接着再起跳时追加, 从跑动直接起跳的第一跳按 ai_charger3_bhop_first_hop_ratio 折算 |
| `ai_charger3_bhop_first_hop_ratio` | `"0.8"` | 从跑动直接起跳的第一跳可拿到的加速度比例, 0.0=不加速只改方向, 1.0=与落地跳相同 (旧行为) |
| `ai_charger3_bhop_min_speed` | `"200"` | 允许连跳的最小速度 |
| `ai_charger3_bhop_max_speed` | `"800"` | 连跳的最大限制速度 |
| `ai_charger3_bhop_before_charge` | `"1"` | 是否允许在冲锋前进行连跳, 0=禁止, 1=允许 |
| `ai_charger3_bhop_no_vision` | `"1"` | 是否允许Charger无目标视野时进行连跳, 0=禁止, 1=允许 |
| `ai_charger3_bhop_nvis_maxang` | `"90.0"` | 无生还者视野时速度向量与视角前向向量在这个角度范围内, 允许连跳 |
| `ai_charger3_target_watch_maxdeg` | `"22.5"` | 目标视角与到 Charger 位置向量夹角小于这个值时, 认为目标正在看着 Charger |
| `ai_charger3_bhop_strafe_mindist` | `"400.0"` | 与目标小于这个距离时, 禁止连跳方向左右偏移 |
| `ai_charger3_bhop_strafe_mindeg` | `"30.0"` | Charger 连跳方向左右随机偏移 (侧向连跳) 的最小偏移角度, 大于 0.0 启用, -1.0 禁用此功能 |
| `ai_charger3_bhop_strafe_maxdeg` | `"55.0"` | Charger 侧向连跳的最大角度 |
| `ai_charger3_bhop_strafe_once_dist` | `"200.0"` | 允许 Charger 侧向连跳一次的最小距离 (距离目标点小于这个距离不允许侧向连跳) |
| `ai_charger3_bhop_strafe_twice_dist` | `"400.0"` | 允许 Charger 侧向连跳两次的最小距离 (距离目标点大于这个距离才允许侧向连跳两次) |
| `_ai_charger3_melee_bait_minrange` | `"15.0"` | 目标拿着近战时, 近战博弈区的最小范围, melee_range + 这个值 |
| `_ai_charger3_melee_bait_maxrange` | `"50.0"` | 目标拿着近战时, 近战博弈区的最大范围, melee_range + 这个值 |
| `ai_charger3_airvec_modify_min_deg` | `"45.0"` | 在空中速度方向与自身到目标方向角度超过这个值进行速度修正 |
| `ai_charger3_airvec_modify_max_deg` | `"89.0"` | 空中转向允许的最大目标偏角, 最大 89 度以禁止反向修正 |
| `ai_charger3_airvec_modify_interval` | `"0.3"` | 空中平滑转向达到配置插值强度的基准时间, 实际以 0.05 秒短步长执行 |
| `_ai_charger3_airvec_modify_lerp` | `"0.3"` | 空中速度方向修正的修正插值因子, 0.1~1.0, 越小转向越平滑, 但是需要更多的帧数, 越大转向越锐利, 需要较少的帧数就可以完成空中转向 |
| `ai_charger3_air_turn_speed_loss` | `"0.12"` | 空中实际转向 90 度时损失的水平速度比例 |
| `ai_charger3_air_speed_floor_ratio` | `"0.50"` | 空中方向修正使用的起跳保存速度下限比例 |
| `ai_charger3_air_turn_budget` | `"30.0"` | 每次离地后空中速度方向最多偏离起跳方向的角度, 用完后按惯性落地, 0 = 不限制 |
| `ai_charger3_air_charge` | `"0"` | 是否允许 Charger 在冲锋态离地且满足起冲条件时主动空中冲锋 (配合 l4d_air_abilities_patch_neri, 仅音理档开启), 0=离地禁止冲锋, 1=允许空中冲锋 |
| `ai_charger3_bait_max_duration` | `"7.0"` | Charger 进入博弈状态的最大允许时间 |
| `ai_charger3_melee_bait_orbit` | `"1"` | 近战博弈处于博弈区内时, 沿目标切向绕圈代替原地急停 (0 = 关闭, 保持原地站定) |
| `ai_charger3_melee_bait_stalemate_switch` | `"0"` | 近战僵持升级到最后一级 (诱骗与强冲都不可行) 时, 是否允许改冲其他生还者 |
| `ai_charger3_melee_bait_blacklist_dur` | `"10.0"` | 因近战僵持放弃某个目标后, 该目标进入选目标黑名单的时长 |
| `ai_charger3_prob_charge_chk_dur` | `"0.5"` | Charger 进入博弈状态概率冲锋的检测间隔 |
| `ai_charger3_prob_charge_prob` | `"0.8"` | Charger 进入博弈状态概率冲锋的概率 |
| `ai_charger3_anti_retreat` | `"1"` | 是否禁止 Charger 逃跑, 0=禁止, 1=允许 |
| `ai_charger3_evade_moveto_refresh_interval` | `"1.0"` | ChargerEvade 追击时检查并刷新 BehaviorMoveTo 目标坐标的间隔 |
| `ai_charger3_path_lookahead_maxdepth` | `"10"` | Charger 向前搜索以当前速度可以一步到达的 PathSegment 的最大深度 |
| `ai_charger3_action_bait` | `"1"` | 是否启用原生 Actions 子状态机 AnneChargerBait（用 ILocomotion::Approach/FaceTowards 取代地面 TeleportEntity 与 Evade BOT_CMD_MOVE，0=秒切回原路径） |
| `ai_charger3_plugin_name` | `"ai_charger3"` | 插件配置参数 |
| `_ai_charger3_state_log_level` | `"1"` | 状态模块的日志记录级别, 1=关闭, 2=控制台输出, 4=log文件输出, 8=聊天框输出, 16=服务器控制台输出, 32=error文件输出, 数字相加 |
| `_ai_charger3_stock_log_level` | `"1"` | 工具模块的日志记录级别, 1=关闭, 2=控制台输出, 4=log文件输出, 8=聊天框输出, 16=服务器控制台输出, 32=error文件输出, 数字相加 |
