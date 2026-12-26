# [ANNE-EXT-01] 有向路网与战术距离场刷特加速拓展 (`anne_spawn_accel`)

> **一句话定位**：Anne 特感 AI 与智能刷特协同体系（Track 2）的核心空间算力底座——通过后台双工作线程、0.2s 双缓冲每生还者反向距离场、`DropToGround` 落点 Hull 安全检测与动态战术代价 A*，将高密度多特服的刷特找点与路网选敌从 SourcePawn 主线程彻底解放。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `ANNE-EXT-01` |
| **所属分类** | Anne AI 协同原生 C++ 拓展（`anne-ai/extensions/anne_spawn_accel`） |
| **当前版本** | `1.7.2` |
| **作者 / 来源** | 东 (`AnneHappy`) · 原创自研 C++ 拓展（含离线单测 `tests/nav_graph_test.cpp`） |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `anne_spawn_accel.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -pthread -static-libgcc -Wl,--strip-debug`)<br>• Windows: `anne_spawn_accel.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `anne_spawn_accel.autoload` · [`gamedata/anne_spawn_accel.games.txt`](../../../gamedata/anne_spawn_accel.games.txt) · [`include/anne_spawn_accel.inc`](../../../include/anne_spawn_accel.inc) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata` + `.inc`，解压至 `left4dead2/` 即可；整套部署推荐下载 `ANNE-AI-SUITE-ALL.zip`） | [`ANNE-EXT-01-anne_spawn_accel.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-01-anne_spawn_accel.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`anne_spawn_accel.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_spawn_accel/bin/anne_spawn_accel.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`anne_spawn_accel.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_spawn_accel/bin/anne_spawn_accel.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`anne_spawn_accel.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_spawn_accel/anne_spawn_accel.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`anne_spawn_accel.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_spawn_accel.games.txt) |
| **SourcePawn 头文件 (`.inc` Raw)** | 放入 `addons/sourcemod/scripting/include/` | [`anne_spawn_accel.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_spawn_accel.inc) |
| **C++ 核心源码 (`extension.cpp` / `nav_graph.cpp`)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_spawn_accel/extension.cpp) · [`nav_graph.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_spawn_accel/nav_graph.cpp) |

---

## 三、核心架构与 Anne AI 协同边界

### 1. 四大核心原生加速子系统

1. **后台双线程有向 Nav 路网图构建与缓存**：读取地图 `TheNavAreas` 有向拓扑、高低落差、梯子、电梯及动态阻挡位（`CNavArea::BlockedBits`），在后台线程池完成有向图构建、坏 Flow 补齐与磁盘 `.anvg` 持久化缓存。
2. **多策略后台刷点候选快照**：支持单目标反向可达搜索、高台加权候选排序（`highGroundDistanceScale`）以及全队多源距离场候选分页拉取（支持实时排除已被控满的生还者而无需重建快照）。
3. **单次 `DropToGround` Hull 安全与 O(1) 可见性快筛**：直读 `TerrorNavArea::m_completeSurvivorVisibility` 在发射线前 O(1) 淘汰暴露区域；在 C++ 中通过 `IEngineTrace` 完成 `MASK_PLAYERSOLID` 落点扫掠（过滤空气墙 `env_player_blocker`、拦截深水区与卡模点）。
4. **0.2s 双缓冲每生还者反向距离场 & 动态战术 A***：每 `0.2s` 后台刷新所有存活生还者的真实有向路网距离场，主线程无锁 O(1) 查询真实绕墙/跨楼层距离（`AnneSpawn_GetNavDistToSurvivor` / `PickNearestSurvivorByNav`），并支持基于 `.nav` 原生 `HidingSpots` 的零射线伏击选点与绕火/绕准星锥动态战术代价 A*。

### 2. 协同插件矩阵（软依赖自动降级）

本拓展为**纯算力 Native 提供方**，不挂载任何引擎 Detour，与通用独立扩展 `EXT-01..06` 及 [`ANNE-EXT-02` `anne_nextbot`](../anne_nextbot/README.md) 完全正交：
- **[`ANNE-AI-01` (`infected_control`)](../../plugins/infected_control/README.md)**：启用原生有向图候选排序与落点安全检测（未安装拓展时自动回退纯 SP 刷点计算）。
- **[`ANNE-AI-10` (`l4d_target_override`)](../../plugins/l4d_target_override/README.md) & [`ANNE-AI-11` (`si_target_limit`)](../../plugins/si_target_limit/README.md)**：使用真实路网有向距离选靶（未安装时自动回退直线欧氏距离）。
- **[`ANNE-AI-12` (`tank_stuck_teleport`)](../../plugins/tank_stuck_teleport/README.md) & [`ANNE-AI-03` (`ai_tank3`)](../../plugins/ai_tank3/README.md)**：使用原生可见性快筛、落点安全检测与路网可达距离评估。
- **[`ANNE-AI-16` (`navgraph_export`)](../../plugins/navgraph_export/README.md)**：导出 `.anvg` 路网拓扑与诊断数据。

---

## 四、安装、核验与离线单测

1. 下载 [`ANNE-EXT-01-anne_spawn_accel.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-01-anne_spawn_accel.zip)（或整套 `ANNE-AI-SUITE-ALL.zip`），解压覆盖至服务端 `left4dead2/` 目录后**重启 SRCDS 进程**。
2. 控制台执行 `sm exts list` 确认 `Anne Spawn Accel (1.7.2)` 状态为 `RUNNING`。
3. 离线运行内置路网图 C++17 单元测试（无需启动游戏服务端）：
   ```bash
   g++ -std=c++17 -O2 -pthread anne-ai/extensions/anne_spawn_accel/nav_graph.cpp anne-ai/extensions/anne_spawn_accel/tests/nav_graph_test.cpp -Ianne-ai/extensions/anne_spawn_accel -o /tmp/nav_graph_test && /tmp/nav_graph_test
   ```

---

## 五、对外 SourcePawn Native 速查（共 37 个接口，`include/anne_spawn_accel.inc`）

| 能力分组 | 核心 Native 接口 |
| --- | --- |
| **路网生命周期与诊断** | `AnneSpawn_IsActive`、`AnneSpawn_NavGraphStart`、`AnneSpawn_NavGraphPump`、`AnneSpawn_NavGraphStop`、`AnneSpawn_NavGraphGetAreaCount`、`AnneSpawn_NavGraphGetEdgeCount`、`AnneSpawn_NavGraphGetDiagnostics`、`AnneSpawn_NavGraphGetPathDistance` |
| **后台刷点候选与遥测** | `AnneSpawn_NavCandidatesPrepare` / `Collect`、`AnneSpawn_NavCandidatesPrepareRanked` / `CollectRanked`、`AnneSpawn_NavCandidatesPrepareTeam` / `CollectTeam` / `CollectTeamEx`、`AnneSpawn_NavCandidatesGetPerf` / `ResetPerf` |
| **落点安全与空间批处理** | `AnneSpawn_SetSurvivorSnapshot`、`AnneSpawn_ClearSurvivorSnapshot`、`AnneSpawn_IsAreaCompletelyVisible`、`AnneSpawn_TestPointSafety` / `TestPointSafetyEx`、`AnneSpawn_ComputePointGeometry`、`AnneSpawn_ComputeGeometryBatch`、`AnneSpawn_SelectTopK`、`AnneSpawn_MapNearest2D`、`AnneSpawn_PathExists` / `ClearPathCache` |
| **距离场与战术规划** | `AnneSpawn_GetNavDistToSurvivor`、`AnneSpawn_PickNearestSurvivorByNav`、`AnneSpawn_FindTacticalAmbushSpot`、`AnneSpawn_ComputeTacticalWaypoint` |
