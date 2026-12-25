# [ANNE-FIX-26] Tank 石头与被拉生还者小僵尸碰撞穿透调整 (`collision_adjustments`)

> 一句话定位：解决竞技与药役对局中“Tank 投出的巨石半空撞在一只普通小僵尸身上莫名碎裂/卡住”、“Tank 石头被地上倒地生还者挡住”以及“被 Smoker 舌头拉拽的生还者被普通丧尸卡住拉不动”三大物理碰撞痛点；内置向原生拓展 [`ANNE-EXT-01` (`anne_fixes`)](../../../extensions/anne_fixes/README.md) 聚合碰撞过滤器的自动让权加速机制。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-26` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/collision_adjustments`） |
| **插件文件名** | `l4d2_collision_adjustments.sp` → `l4d2_collision_adjustments.smx` |
| **当前版本** | `1.4` |
| **作者 / 来源** | Sir · AnneHappy 实体类型数组 `O(1)` 快筛与 `anne_fixes` 原生让权版 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `collisionhook` 扩展 |
| **可选原生接管扩展** | [`ANNE-EXT-01` (`anne_fixes`)](../../../extensions/anne_fixes/README.md)（激活时本插件仅同步配置与状态，将高频 `PassServerEntityFilter` 100% 移交 C++ 执行） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录） | [`ANNE-FIX-26-collision_adjustments.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-26-collision_adjustments.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_collision_adjustments.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/collision_adjustments/l4d2_collision_adjustments.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_collision_adjustments.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/collision_adjustments/l4d2_collision_adjustments.sp) |

## 核心功能与原生拓展自动让权说明

### 1. 三项精细物理碰撞过滤开关
- **Tank 飞石穿透小僵尸（`collision_tankrock_common`，默认 `1`）**：防止 Tank 精心预判投出的石头在飞行轨迹上擦碰路边普通丧尸而被提前引爆或卡住。
- **Smoker 拉人穿透小僵尸（`collision_smoker_common`，默认 `0`）**：开启后处于 `tongue_grab` 被拉拽途中的生还者可穿过普通丧尸，避免尸潮把被拉生还者原地卡死。
- **Tank 飞石穿透已倒地/阵亡生还者（`collision_tankrock_incap`，默认 `0`）**：开启后防止倒地队友充当人体盾牌挡下砸向后排站立队友的巨石。

### 2. 与 `ANNE-EXT-01` (`anne_fixes`) 的自动让权机制（Automatic Yield）
> [!IMPORTANT]
> 引擎物理射线与移动碰撞过滤函数 `PassServerEntityFilter`（即 `CollisionHook` 的 `CH_PassFilter`）在多特与尸潮爆发时**每秒触发数万至数十万次**，是 SourcePawn 插件最昂贵的 CPU 热点之一！
> - **C++ 原生聚合热让权**：当检测到 **[`ANNE-EXT-01` `anne_fixes`](../../../extensions/anne_fixes/README.md)** 拓展在线时，本插件通过 `AnneFixes_SetCollisionAdjustConfig` 与 `AnneFixes_SetClientPulled` 将当前 3 个 ConVar 配置及被拉玩家状态实时推送至 C++ 拓展内存，并启用 `AnneFixes_SetPassFilterRule(AnneFixesPassFilter_CollisionAdjust, true)`。此时本插件的 `CH_PassFilter` 首行检测到 `g_bAnnePassFilterActive == true` 即刻 `Plugin_Continue` 短路退出，由 `anne_fixes` 在单一 C++ 原生 `PassServerEntityFilter` Detour 内一次性完成碰撞裁决！
> - **纯插件优化回退**：即使在未安装 `anne_fixes` 的服务器上，Anne `1.4` 版也已将原版每次在 `CH_PassFilter` 内调 `GetEdictClassname` 字符串比较的低效写法重构为 `OnEntityCreated` 预分类 `iEntityType[MAX_EDICTS]` 整数查表，遇到非 `infected` / `tank_rock` 组合 `O(1)` 立即放行。

## 安装方法

1. 确保服务器已安装 `CollisionHook` 扩展（推荐同时安装 [`ANNE-EXT-01` `anne_fixes`](../../../extensions/anne_fixes/README.md)）。
2. 下载 [`ANNE-FIX-26-collision_adjustments.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-26-collision_adjustments.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d2_collision_adjustments`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 范围 | 说明 |
| --- | --- | --- | --- |
| `collision_tankrock_common` | `1` | `0 / 1` | Tank 投掷的巨石是否直接穿透普通小僵尸而不被挡停（`1`=穿透，`0`=原版碰撞） |
| `collision_smoker_common` | `0` | `0 / 1` | 被 Smoker 舌头拉拽途中的生还者是否穿透普通小僵尸 |
| `collision_tankrock_incap` | `0` | `0 / 1` | Tank 投掷的巨石是否穿透已经处于倒地（或死亡）状态的生还者 |
