# [ANNE-GP-42] 生还者身份保持、跨代索引池与最少重复重排三件套 (`survivor_identity_manager`)

> 一句话定位：Anne 多人八人跨代生还者底层真身份治理三件套——在出生构造流程同步注入角色彻底消除闲置/接管丢动画 Bug，统一接管一代图二代八人索引池，并提供最少重复角色自动重排。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-42` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/survivor_identity_manager`） |
| **当前版本** | `1.0.1`（`set_manager 1.0.1` / `identity_manager 1.0.0` / `setleast 1.0.0`） |
| **作者 / 来源** | Easy, DeepSeek, AnneHappy (东) · 原创模块化自研三件套 |
| **编译平台** | 跨平台（`Linux / Windows` 含三份双端签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、配套三份 `gamedata/l4d2_survivor_*.txt` |
| **可选联动** | [`ANNE-GP-41` (`survivor_identity_select`)](../survivor_identity_select/README.md) · [`ANNE-GP-43` (`restart_equipment_manager`)](../restart_equipment_manager/README.md) · [`ANNE-GP-44` (`cameo_isolation`)](../cameo_isolation/README.md) · [`ANNE-GP-45` (`survivor_slot_mirror`)](../survivor_slot_mirror/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（一键打包 3 个 `.smx`、3 份双端 `gamedata`、翻译与公共 `.inc`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-42-survivor_identity_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-42-survivor_identity_manager.zip) |
| **预编译插件 1 (`.smx` Raw)** | 出生期身份保持核心（放入 `addons/sourcemod/plugins/`） | [`l4d2_survivor_identity_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_manager/l4d2_survivor_identity_manager.smx) |
| **预编译插件 2 (`.smx` Raw)** | 跨代生还者索引池管理器（放入 `addons/sourcemod/plugins/`） | [`l4d2_survivor_set_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_manager/l4d2_survivor_set_manager.smx) |
| **预编译插件 3 (`.smx` Raw)** | 最少重复角色整理器（放入 `addons/sourcemod/plugins/`） | [`l4d2_survivor_identity_setleast.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_manager/l4d2_survivor_identity_setleast.smx) |
| **插件源码 (`.sp` Raw × 3)** | 审阅或二次开发 | [`l4d2_survivor_identity_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_manager/l4d2_survivor_identity_manager.sp) · [`l4d2_survivor_set_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_manager/l4d2_survivor_set_manager.sp) · [`l4d2_survivor_identity_setleast.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_manager/l4d2_survivor_identity_setleast.sp) |
| **公共头文件 (`.inc` Raw)** | 跨插件索引池与出生身份锁契约 | [`l4d2_survivor_set.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_survivor_set.inc) |
| **配套签名 (`gamedata` Raw × 3)** | Linux / Windows 双端 Detour 与 SDKCall 签名（放入 `addons/sourcemod/gamedata/`） | [`l4d2_survivor_identity_manager.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_survivor_identity_manager.txt) · [`l4d2_survivor_set_manager.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_survivor_set_manager.txt) · [`l4d2_survivor_identity_setleast.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_survivor_identity_setleast.txt) |
| **翻译文件 (`translations` Raw)** | Bot 角色名多语言映射（放入 `addons/sourcemod/translations/`） | [`l4d2_survivor_identity_manager.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_survivor_identity_manager.phrases.txt) |

## 核心功能与解耦架构说明

本套件按单一职责拆分为 3 个通过 `include/l4d2_survivor_set.inc` 协同的独立子插件，彻底根治传统 `l4d_survivor_identity_fix` 事后强改 `SetEntityModel` 引发的“生还者全身T字滑行无动画”顽疾：

1. **`l4d2_survivor_identity_manager`（出生期作用域注入身份保持）**：
   - **核心原理**：引擎的动画状态机 `CTerrorPlayerAnimState` 仅在实体构造与出生阶段按当时模型创建一次且永不重建；事后改模必然导致动画状态机与新模型骨骼序列失配。本插件改为在 `ReplaceWithBot` / `TakeOverBot`（Pre 压栈、Post 弹栈）同步调用链内的 `SetCharacter` Pre/Post 阶段直接注入目标角色与已预缓存标准模型，保证从构造第一帧起模型与动画状态机 100% 对齐，多人同帧并发闲置/接管互不串号。
   - **过关状态衔接**：拦截 `CreateInfoTransitioningPlayers` 与 `FillRemainingSurvivorTeamSlotsWithBots`，保证安全屋过关前后真人与 Bot 的八人角色身份稳定继承。
2. **`l4d2_survivor_set_manager`（引擎生还者索引池管理器）**：
   - 在 `OnMapStart` 预缓存就绪后通过 DHooks Post 拦截 `CTerrorGameRules::GetSurvivorSet` 与 `FastGetSurvivorSet`，在一代地图开启 `survivor_set = 2`（解锁 0~7 全部八名一二代角色），并通过 `L4D2_SurvivorSet_GetEffective()` Native 与 `L4D2_OnSurvivorSetChanged` Forward 统一通知上层选人或刷 Bot 插件。
3. **`l4d2_survivor_identity_setleast`（最少重复角色分配与整理器）**：
   - 从选人插件中独立拆出的角色去重器，提供管理员指令 `sm_setleast` 及 `L4D2_SetLeast_Run()` Native；当检测到一代图已解锁二代八人池且开启 `l4d1_home` 时，优先按 `4,5,6,7,0,1,2,3` 顺序先排满一代主角（Bill/Zoey/Francis/Louis）再补二代角色，兼顾原图代入感与多人不重样。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-42-survivor_identity_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-42-survivor_identity_manager.zip)，解压覆盖至服务端 `left4dead2/` 目录（3 个 `.smx`、3 份 `gamedata`、翻译与 `.inc` 一次性全部就位）。
2. **手动单文件安装**：
   - 将 3 个 `.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 3 个对应的 `.txt` 放入 `left4dead2/addons/sourcemod/gamedata/`。
   - 将 `l4d2_survivor_identity_manager.phrases.txt` 放入 `left4dead2/addons/sourcemod/translations/`。
3. 推荐与 [`ANNE-GP-41` (`survivor_identity_select`)](../survivor_identity_select/README.md) 及 [`ANNE-GP-43..45`](../restart_equipment_manager/README.md) 组合使用；**切勿与旧版 `l4d_survivor_identity_fix` 或 `ABM` 的 `abm_identityfix 1` 同时开启**。

## 核心参数与指令（ConVars, Commands & Natives）

### 1. `l4d2_survivor_identity_manager`

| 参数 / 指令 / Native | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d2_survivor_identity_manager_enabled` | `"1"` (`0 ~ 1`) | 是否启用生还者闲置/接管/过关出生期身份保持 |
| `l4d2_survivor_identity_manager_setleast` | `"1"` (`0 ~ 1`) | 新生还者生成时是否自动优先分配当前场上重复次数最少的角色（需同装 `set_manager`） |
| `l4d2_survivor_identity_manager_setleast_l4d1_home` | `"1"` (`0 ~ 1`) | 一代地图解锁二代角色池后，新生还者自动分配时是否仍优先排一代四人主角 |
| `l4d2_survivor_identity_manager_debug` | `"0"` (`0 ~ 1`) | 是否输出作用域栈与 `SetCharacter` 注入调试日志 |
| `sm_survivor_identity_status` | `ADMFLAG_ROOT` (`z`) | 查看当前所有在场生还者的身份绑定快照与插件运行状态 |
| `L4D2_IdentityManager_ReleaseNewChar(int client)` | Public Native | 供外部选角插件在手动换角后释放该客户端的新生儿身份预约锁 |

### 2. `l4d2_survivor_set_manager`

| 参数 / Native / Forward | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `Identity_of_l4d2_in_l4d1_map` | `"1"` (`0 ~ 1`) | 是否在一代地图启用二代八人生还者索引池（`survivor_set = 2`） |
| `l4d2_survivor_set_manager_debug` | `"0"` (`0 ~ 1`) | 是否输出索引池切换与 Detour 调试日志 |
| `L4D2_SurvivorSet_GetEffective()` | Public Native | 返回当前引擎实际生效的生还者索引集（`1` = 一代 4 人，`2` = 二代 8 人） |
| `L4D2_OnSurvivorSetChanged(int newSet)` | Global Forward | 当地图切换或开关翻转导致生效索引池改变时广播通知 |

### 3. `l4d2_survivor_identity_setleast`

| 参数 / 指令 / Native | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d2_survivor_identity_setleast_l4d1_home` | `"1"` (`0 ~ 1`) | 一代图扩展为八人池后执行重排时是否让一代主角（4~7）优先出场（检测到 `set_manager` 时自动注册） |
| `l4d2_survivor_identity_setleast_debug` | `"0"` (`0 ~ 1`) | 是否输出最少重复重排顺序计算日志 |
| `sm_setleast` | `ADMFLAG_ROOT` (`z`) | 立即重排全场所有生还者角色，使重复角色数量降至最低 |
| `L4D2_SetLeast_Run()` / `L4D2_SetLeast_IsAvailable()` | Public Native | 供 `set_manager` 在关闭八人池时自动触发一次全队合法角色收敛 |
