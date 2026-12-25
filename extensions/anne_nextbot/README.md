# [ANNE-EXT-02] Anne NextBot 调度与路径快照守护拓展 (`anne_nextbot`)

> **一句话定位**：L4D2 SourceMod 原生 C++ NextBot 基础设施扩展——提供 **`SurvivorBot::IsReachable` 空指针防崩**、**刷特期 Steam 详情上报节流**、**Bot 冗余全图实体扫描跳过**、**分兵种 NextBot 刷新频率调度**，以及全服唯一的 **`PathFollower::Update` 安全路径快照分发 Broker**。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `ANNE-EXT-02` |
| **所属分类** | 原生与定制 C++ 拓展（`extensions/anne_nextbot`） |
| **当前版本** | `1.4.1` |
| **作者 / 来源** | 东 (`AnneHappy`) · 原创自研 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `anne_nextbot.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `anne_nextbot.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `anne_nextbot.autoload` · [`gamedata/anne_nextbot.games.txt`](../../gamedata/anne_nextbot.games.txt) · [`include/anne_nextbot.inc`](../../include/anne_nextbot.inc) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata` + `.inc`，解压至 `left4dead2/` 即可） | [`ANNE-EXT-02-anne_nextbot.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-02-anne_nextbot.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`anne_nextbot.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_nextbot/bin/anne_nextbot.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`anne_nextbot.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_nextbot/bin/anne_nextbot.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`anne_nextbot.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_nextbot/anne_nextbot.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`anne_nextbot.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_nextbot.games.txt) |
| **SourcePawn 头文件 (`.inc` Raw)** | 放入 `addons/sourcemod/scripting/include/` | [`anne_nextbot.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_nextbot.inc) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_nextbot/extension.cpp) |

---

## 三、核心能力与模块解耦边界

### 1. 引擎与服务端常驻守护（无需 `.smx` 注册，加载即生效）

1. **`SurvivorBot::IsReachable` 空指针防崩 (`anne_nextbot_isreachable_fix`)**：修复 Valve Source 引擎经典崩溃（#3432），在 `SurvivorBot::IsReachable(CBaseEntity*)` 入口拦截 `NULL` 实体指针并安全返回 `false`。在 Linux 服务端上**可直接独立替代 `IsReachable_Detour.smx`**（若两者并存，`IsReachable_Detour.smx` 会自动卸下自身 DHooks 钩子保持零开销）。
2. **Steam 服务器详情上报合并节流 (`anne_nextbot_throttle_server_details`)**：高特感多特服频繁生成与踢出特感 Bot 时，使用 `1.5s` dirty-flag 合并冗余 `CSteam3Server::SendUpdatedServerDetails()` 调用，同时对**真人玩家进退和换图保持 0 延迟立即上报**，消除刷波瞬间的主线程打包尖峰。
3. **跳过 FakeClient 冗余 `PostClientActive` 全实体扫描 (`anne_nextbot_skip_bot_postclientactive`)**：开图首次预热完成后，对已确认的特感/生还 FakeClient 跳过重复的全图实体 `PostClientActive` 遍历，显著降低 10+ 特同刷时的单帧抖动。

### 2. NextBot 分兵种刷新调度器（配合 `npc_manager`）

- 原生拦截 `NextBotManager::Register` / `UnRegister` / `ShouldUpdate`（Linux & Windows 双端支持），按 10 类角色（普感、7 类特感、Witch、生还 Bot）独立刷新间隔在 C++ 层直接判定是否跳过当前 Tick 更新，彻底省去每帧每实体的 SourcePawn DHooks 回调。

### 3. 全服唯一 `PathFollower::Update` 快照 Broker 与跳跃射线算力

- 统一承担全服**唯一的 `PathFollower::Update(INextBot*)` Detour**，避免 `ai_tank3`、`ai_charger3`、`ai_boomer3`、`ai_spitter3` 等多个特感 AI 插件重复挂载同一 Detour 引发冲突或悬垂裸指针崩溃。
- 在 C++ 侧将路径段安全拷贝为有界值快照后按兵种分发 Forward，并提供原生 `AnneNextBot_GetLookAheadGoal`（多步前瞻选点）与 `AnneNextBot_IsJumpRouteSafe`（带 64 次采样保护的连跳落点射线检测）。

---

## 四、安装与核验步骤

1. 下载 [`ANNE-EXT-02-anne_nextbot.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-02-anne_nextbot.zip)，直接解压覆盖至服务端 `left4dead2/` 目录。
2. **重启 SRCDS 进程**以加载新版共享库。
3. 在服务端控制台执行：
   ```text
   sm exts list
   sm_anne_nextbot_status
   ```
   核对扩展版本 `1.4.1`、3 项引擎守护状态及各特感 `PathFollower` 消费者统计。

---

## 五、ConVars、诊断命令与 SourcePawn API

### 1. ConVars 与控制台命令

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `anne_nextbot_isreachable_fix` | `1` | 启用 C++ 原生 `SurvivorBot::IsReachable` 空指针防崩（`0` 回退至 SP 插件） |
| `anne_nextbot_throttle_server_details` | `1` | 合并 Bot 频繁增删引起的 `SendUpdatedServerDetails`（真人变动与换图立即放行） |
| `anne_nextbot_skip_bot_postclientactive` | `1` | 地图预热后跳过 FakeClient 冗余全图实体 `PostClientActive` 扫描 |
| `sm_anne_nextbot_status` | *(命令)* | 输出调度器命中率、7 类特感路径消费者延迟、引擎守护拦截次数与跳跃射线统计 |

### 2. 对外 SourcePawn Natives & Forwards（`include/anne_nextbot.inc`）

- 状态与调度：`AnneNextBot_IsActive`、`AnneNextBot_IsPathBrokerActive`、`AnneNextBot_IsReachableFixActive`、`AnneNextBot_Configure`、`AnneNextBot_Disable`
- 路径快照与改写：`AnneNextBot_SetPathConsumer`、`AnneNextBot_GetPathSnapshotInfo`、`AnneNextBot_GetPathSegment`、`AnneNextBot_SetPathGoal`、`AnneNextBot_InvalidatePath`
- 几何与射线：`AnneNextBot_GetLookAheadGoal`、`AnneNextBot_IsJumpRouteSafe`
- 分兵种路径更新 Forwards：`AnneNextBot_OnTankPathSnapshotUpdated`、`AnneNextBot_OnChargerPathSnapshotUpdated`、`AnneNextBot_OnBoomerPathSnapshotUpdated`、`AnneNextBot_OnSpitterPathSnapshotUpdated`、`AnneNextBot_OnSmokerPathSnapshotUpdated`、`AnneNextBot_OnHunterPathSnapshotUpdated`、`AnneNextBot_OnJockeyPathSnapshotUpdated`
