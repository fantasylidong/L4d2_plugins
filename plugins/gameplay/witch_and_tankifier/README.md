# [ANNE-GP-37] 全地图 Tank 与 Witch 固定路程刷新控制器 (`witch_and_tankifier`)

> 一句话定位：统一接管每张地图的导演系统 Tank 与 Witch 路程刷新区间、静态禁刷表与巫克避让间距，并提供防一局多克保护与跨插件 Native 接口。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-37` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/witch_and_tankifier`） |
| **当前版本** | `2.4.1` |
| **作者 / 来源** | CanadaRox, Sir, devilesk, Derpduck, Forgetest, AnneHappy (东) · 竞技对抗核心适配 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、`l4d2lib`、`l4d2util` |
| **可选联动** | [`ANNE-GP-36` (`boss_vote`)](../boss_vote/README.md) · [`ANNE-GP-38` (`tank_control_eq`)](../tank_control_eq/README.md) · `l4d2_boss_percents` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx` 与 `witch_and_tankifier.inc` 公共头文件，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-37-witch_and_tankifier.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-37-witch_and_tankifier.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`witch_and_tankifier.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/witch_and_tankifier/witch_and_tankifier.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`witch_and_tankifier.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/witch_and_tankifier/witch_and_tankifier.sp) |
| **公共头文件 (`.inc` Raw)** | 供 `l4d_boss_vote` 等插件调用路程校验与改点 Native | [`witch_and_tankifier.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/witch_and_tankifier.inc) |

## 核心功能与解耦架构说明

- **统一接管地图 Boss 路程生成**：基于地图 `mapinfo.txt`（`l4d2lib`）与 `versus_boss_flow_min` / `versus_boss_flow_max` 计算每张地图合法的 Tank 与 Witch 路程区间，支持通过服务端配置指令 `static_tank_map` / `static_witch_map` 登记固定救援或剧情 Boss 地图（跳过额外随机路程 Boss）。
- **Witch 避让 Tank 区间计算**：通过 `sm_witch_avoid_tank_spawn` 在 Tank 刷新百分比前后划定对称禁刷缓冲带，防止对抗/多特推进中同一路程点同时遭遇路程 Tank 与拦路 Witch。
- **Anne 定制单回合单路程克保护**：新增回合级 `g_bTankSpawnedThisRound` 状态追踪与 `TANK_CHANGE_COOLDOWN`（`3.0s`）冷却锁，并对外暴露 `IsTankSpawnedThisRound()` 与 `GetTankChangeCooldown()` Native；当本回合路程克已刷出后禁止再次重设并重新激活导演路程克，彻底阻断中途改克导致的一局双克异常。
- **解耦设计**：专注底层 `L4D2Direct_SetVSTankFlowPercent` / `SetVSWitchFlowPercent` 与合法区间几何运算，上层交互与投票界面完全交由 [`ANNE-GP-36` (`boss_vote`)](../boss_vote/README.md) 独立实现。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-37-witch_and_tankifier.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-37-witch_and_tankifier.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 确保服务端已安装 `left4dhooks` 与 `l4d2lib`。
   - 将 `witch_and_tankifier.smx` 放入 `left4dead2/addons/sourcemod/plugins/`（二次开发可同步放入 `include/witch_and_tankifier.inc`）。
   - 在模式或服务器 `cfg` 中按需写入 `static_tank_map <mapname>` / `static_witch_map <mapname>`。
3. 重启服务器或执行 `sm plugins load witch_and_tankifier`。

## 核心参数与指令（ConVars, Commands & Natives）

| 参数 / 指令 / Native | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `sm_tank_can_spawn` | `"1"` (`0.0 ~ 1.0`) | 全局是否允许本插件在非静态地图安排路程 Tank 刷新 |
| `sm_witch_can_spawn` | `"1"` (`0.0 ~ 1.0`) | 全局是否允许本插件在非静态地图安排路程 Witch 刷新 |
| `sm_witch_avoid_tank_spawn` | `"20"` (`0.0 ~ 100.0`) | Witch 必须避开 Tank 刷新点的最小总路程跨度百分比（在 Tank 点左右各占一半） |
| `sm_tank_witch_debug` | `"0"` (`0.0 ~ 1.0`) | 调试日志开关（开启后输出有效 Flow 区间计算明细） |
| `static_tank_map <map>` | 服务端配置指令 | 将指定地图标记为静态固定 Tank 图（插件不再额外注入随机路程 Tank） |
| `static_witch_map <map>` | 服务端配置指令 | 将指定地图标记为静态固定 Witch 图（插件不再额外注入随机路程 Witch） |
| `reset_static_maps` | 服务端配置指令 | 清空已登记的全部静态 Tank / Witch 地图列表 |
| `sm_tank_witch_debug_info` | `ADMFLAG_KICK` (`c`) | 打印当前地图的 Tank / Witch 合法路程区间与当前激活状态诊断 |
| `sm_tank_witch_debug_test` | 控制台调试指令 | 在启用 `sm_tank_witch_debug 1` 时测试当前随机区间采样结果 |
| `sm_tank_witch_debug_profiler` | 控制台调试指令 | 在调试模式下运行采样性能基准剖析 |
| `SetTankPercent` / `SetWitchPercent` | Public Native | 校验并动态更新本局 Tank / Witch 刷新路程百分比（声明于 `witch_and_tankifier.inc`） |
| `IsTankSpawnedThisRound` / `GetTankChangeCooldown` | Public Native | 查询本回合路程克是否已刷出以及改克剩余冷却秒数 |
