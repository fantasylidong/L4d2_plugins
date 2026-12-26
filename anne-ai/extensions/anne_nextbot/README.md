# [ANNE-EXT-02] Anne AI 路径快照分发与跳跃射线拓展 (`anne_nextbot`)

> **一句话定位**：Anne 特感 AI 3.0 状态机体系（Track 2）的原生 C++ 路径中枢——提供全服唯一的 **`PathFollower::Update` 有界路径快照分发 Broker**、**多步前瞻选点 `GetLookAheadGoal`** 与**连跳落点安全射线检测 `IsJumpRouteSafe`**，且在 `1.5.0` 版本中已将通用引擎 Bot 守护完全剥离至 [`EXT-05` `l4d2_bot_perf_guard`](../../../extensions/l4d2_bot_perf_guard/README.md)，支持两者在同一台服务器上 **100% 零重复 Detour 同时挂载**。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `ANNE-EXT-02` |
| **所属分类** | Anne AI 协同原生 C++ 拓展（`anne-ai/extensions/anne_nextbot`） |
| **当前版本** | `1.5.0` |
| **作者 / 来源** | 东 (`AnneHappy`) · 原创自研 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `anne_nextbot.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `anne_nextbot.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `anne_nextbot.autoload` · [`gamedata/anne_nextbot.games.txt`](../../../gamedata/anne_nextbot.games.txt) · [`include/anne_nextbot.inc`](../../../include/anne_nextbot.inc) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata` + `.inc`，解压至 `left4dead2/` 即可；整套部署推荐下载 `ANNE-AI-SUITE-ALL.zip`） | [`ANNE-EXT-02-anne_nextbot.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-02-anne_nextbot.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`anne_nextbot.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_nextbot/bin/anne_nextbot.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`anne_nextbot.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_nextbot/bin/anne_nextbot.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`anne_nextbot.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_nextbot/anne_nextbot.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`anne_nextbot.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_nextbot.games.txt) |
| **SourcePawn 头文件 (`.inc` Raw)** | 放入 `addons/sourcemod/scripting/include/` | [`anne_nextbot.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_nextbot.inc) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/extensions/anne_nextbot/extension.cpp) |

---

## 三、核心能力与 `1.5.0` 职责去重设计

### 1. 全服唯一 `PathFollower::Update` 快照 Broker

- 统一承担全服**唯一的 `PathFollower::Update(INextBot*)` Detour**，避免 [`ai_tank3`](../../plugins/ai_tank3/README.md)、[`ai_charger3`](../../plugins/ai_charger3/README.md)、[`ai_boomer3`](../../plugins/ai_boomer3/README.md)、[`ai_spitter3`](../../plugins/ai_spitter3/README.md)、[`ai_smoker3`](../../plugins/ai_smoker3/README.md)、[`ai_hunter2`](../../plugins/ai_hunter2/README.md)、[`ai_jockey2`](../../plugins/ai_jockey2/README.md) 等多个特感 AI 插件重复挂载同一 Detour 引发冲突或悬垂裸指针崩溃。
- 仅在至少一个 AI 插件通过 `AnneNextBot_SetPathConsumer` 注册监听时才开启 `PathFollower::Update` Detour；在 C++ 侧将路径段安全拷贝为有界值快照后按兵种分发 Forward，退出回调瞬间立即抹除所有底层裸段指针引用。

### 2. 原生 C++ 路径前瞻与连跳落点安全射线算力

- **`AnneNextBot_GetLookAheadGoal`**：在 C++ 内执行带每客户端每 Tick 6 次射线预算保护的多步路径前瞻与横向偏移选点，彻底省去高频跨虚拟机 `TR_TraceHullFilter` 回调。
- **`AnneNextBot_IsJumpRouteSafe`**：在 C++ 内执行空中包络碰撞与最多 64 点采样保护的地面落差/断崖检测，杜绝特感连跳坠崖或撞死角。

### 3. 与 `EXT-05` (`l4d2_bot_perf_guard`) 的无冲突正交边界

- 原 `1.4.x` 中的 3 项通用服务端 Bot 守护（`SurvivorBot::IsReachable` 空指针防崩、`SendUpdatedServerDetails` 1.5s 节流、`FakeClient PostClientActive` 跳过）已独立提取为通用拓展 [`EXT-05` `l4d2_bot_perf_guard`](../../../extensions/l4d2_bot_perf_guard/README.md)，本拓展不再安装这 3 组 Detour。
- 为保持 `include/anne_nextbot.inc` 100% 二进制与源码 ABI 兼容，`AnneNextBot_Configure` 与 `AnneNextBot_IsReachableFixActive`（恒返回 `false`）原样保留。推荐 Anne AI 生产服同时安装 `EXT-05`（负责通用 Bot 防崩与刷波降载）+ `ANNE-EXT-01` + `ANNE-EXT-02` + [`EXT-06` `actions`](../../../extensions/actions/README.md)。

---

## 四、安装与核验步骤

1. 下载 [`ANNE-EXT-02-anne_nextbot.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-02-anne_nextbot.zip)（或整套 `ANNE-AI-SUITE-ALL.zip`），直接解压覆盖至服务端 `left4dead2/` 目录。
2. **重启 SRCDS 进程**以加载新版共享库。
3. 在服务端控制台执行：
   ```text
   sm exts list
   sm_anne_nextbot_status
   ```
   核对扩展版本 `1.5.0`、`pathBroker=on` 及 7 类特感 `PathFollower` 消费者统计。

---

## 五、诊断命令与 SourcePawn API（`include/anne_nextbot.inc`）

- **控制台诊断命令**：`sm_anne_nextbot_status`（输出调度器状态、7 类特感路径消费者延迟与原生前瞻/跳跃射线统计）。
- **状态与调度 Natives**：`AnneNextBot_IsActive`、`AnneNextBot_IsPathBrokerActive`、`AnneNextBot_IsReachableFixActive`（ABI 兼容保留）、`AnneNextBot_Configure`
- **路径快照与改写 Natives**：`AnneNextBot_SetPathConsumer`、`AnneNextBot_GetPathSnapshotInfo`、`AnneNextBot_GetPathSegment`、`AnneNextBot_SetPathGoal`、`AnneNextBot_InvalidatePath`
- **几何与射线 Natives**：`AnneNextBot_GetLookAheadGoal`、`AnneNextBot_IsJumpRouteSafe`
- **分兵种路径更新 Forwards**：`AnneNextBot_OnTankPathSnapshotUpdated`、`AnneNextBot_OnChargerPathSnapshotUpdated`、`AnneNextBot_OnBoomerPathSnapshotUpdated`、`AnneNextBot_OnSpitterPathSnapshotUpdated`、`AnneNextBot_OnSmokerPathSnapshotUpdated`、`AnneNextBot_OnHunterPathSnapshotUpdated`、`AnneNextBot_OnJockeyPathSnapshotUpdated`
