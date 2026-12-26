# [EXT-05] Bot 防崩与多特刷波性能守护拓展 (`l4d2_bot_perf_guard`)

> **一句话定位**：专为多特服、战役服与对抗服设计的零依赖独立原生 C++ 性能守护拓展——加载即启用 **`SurvivorBot::IsReachable(NULL)` 空指针防崩**、**特感 Bot 高频进出时的 Steam 服务器详情 1.5s 合并节流**、**FakeClient 冗余全图实体 `PostClientActive` 扫描跳过**三大引擎级优化，并提供**按需懒挂载的纯 ConVar 驱动 10 兵种 NextBot Tick 调度器**（与 [`ANNE-EXT-02` `anne_nextbot`](../../anne-ai/extensions/anne_nextbot/README.md) 彻底去重，可零冲突同时安装）。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `EXT-05` |
| **所属分类** | 通用独立 C++ 拓展（`extensions/l4d2_bot_perf_guard`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研独立 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `l4d2_bot_perf_guard.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `l4d2_bot_perf_guard.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `l4d2_bot_perf_guard.autoload` · [`gamedata/l4d2_bot_perf_guard.games.txt`](../../gamedata/l4d2_bot_perf_guard.games.txt) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`EXT-05-l4d2_bot_perf_guard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-05-l4d2_bot_perf_guard.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_bot_perf_guard.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_bot_perf_guard/bin/l4d2_bot_perf_guard.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_bot_perf_guard.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_bot_perf_guard/bin/l4d2_bot_perf_guard.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`l4d2_bot_perf_guard.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_bot_perf_guard/l4d2_bot_perf_guard.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`l4d2_bot_perf_guard.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_bot_perf_guard.games.txt) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_bot_perf_guard/extension.cpp) |

---

## 三、核心功能与零冲突架构设计

### 1. 三项默认开启的常驻防崩与刷波降载优化

1. **`SurvivorBot::IsReachable(NULL)` 空指针防崩 (`l4d2_bot_fix_isreachable = 1`)**：修复 Valve Source 引擎经典崩溃（#3432），在 `SurvivorBot::IsReachable(CBaseEntity*)` 入口直接拦截 `NULL` 实体指针并返回 `false`，无需额外挂载 SourcePawn DHooks 插件。
2. **Steam 服务器详情上报 1.5s 合并节流 (`l4d2_bot_throttle_server_details = 1`)**：多特服一波同时生成或踢出 6~16 个特感 FakeClient 时，原版引擎每次增删槽位都会同步触发 `CSteam3Server::SendUpdatedServerDetails()` 打包上报；本拓展采用 `1.5s` dirty-flag 合并冗余 Bot 变动上报，而对**真人玩家进退和换图保持 `0ms` 立即直通**。
3. **跳过 FakeClient 冗余 `PostClientActive` 全实体扫描 (`l4d2_bot_skip_postclientactive = 1`)**：地图完成首次 `PostClientActive` 预热后，对经过 `IsFakeClient()` + 无 `INetChannelInfo` 双重确认的 Bot 跳过每次刷特时的全图 2048 实体遍历，显著削平 10+ 特同刷时的单帧微卡顿。

### 2. 按需懒挂载的独立 ConVar 分兵种 NextBot Tick 调度器

- **`l4d2_bot_tick_schedule` 默认 `"0"`**：未开启时**完全不安装 `NextBotManager::{Register,UnRegister,ShouldUpdate}` 任何 Detour**，因此无论与 [`ANNE-EXT-02` `anne_nextbot`](../../anne-ai/extensions/anne_nextbot/README.md) 还是其他第三方 NextBot 插件同装均 **100% 零 Detour 重叠冲突**。
- 当独立服务器无需整套 Anne AI、只想在 60/100-tick 服降低海量普感尸潮的 NextBot CPU 占用并加快 Tank/Charger 寻路响应时，仅需在 `server.cfg` 中设 `l4d2_bot_tick_schedule 1`，即可通过下方 `l4d2_bot_ticks_*` ConVars 在 Linux & Windows 双端原生调度 10 类角色刷新间隔（无需任何配套 `.smx` 插件）。

---

## 四、安装与核验步骤

1. 下载 [`EXT-05-l4d2_bot_perf_guard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-05-l4d2_bot_perf_guard.zip)，直接解压覆盖至服务端 `left4dead2/` 目录。
2. **重启 SRCDS 进程**使拓展在启动期挂载。
3. 在服务端控制台执行：
   ```text
   sm exts list
   sm_l4d2_bot_perf_status
   ```
   核对 3 项常驻守护与可选 Tick 调度器的实时统计。

---

## 五、ConVars 与诊断命令

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_bot_fix_isreachable` | `1` | 启用 `SurvivorBot::IsReachable(NULL)` 空指针防崩 |
| `l4d2_bot_throttle_server_details` | `1` | 合并 FakeClient 频繁进退触发的 `SendUpdatedServerDetails`（真人进退与换图 `0ms` 直通） |
| `l4d2_bot_skip_postclientactive` | `1` | 地图预热后跳过 FakeClient 冗余全图实体 `PostClientActive` 扫描 |
| `l4d2_bot_tick_schedule` | `0` | 独立 NextBot 分兵种 Tick 调度器总开关（`0` 不挂载任何 `NextBotManager` Detour；`1` 动态安装启用） |
| `l4d2_bot_ticks_global` | `0` | 全局基准 Tick（`0` 按服务端当前 Tickrate 与 `nb_update_frequency` 自动换算；`>=1` 手动指定） |
| `l4d2_bot_ticks_common` | `3` | 普感丧尸（Common Infected）NextBot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_smoker` | `2` | Smoker Bot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_boomer` | `2` | Boomer Bot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_hunter` | `2` | Hunter Bot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_spitter` | `2` | Spitter Bot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_jockey` | `2` | Jockey Bot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_charger` | `1` | Charger Bot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_witch` | `3` | Witch 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_tank` | `1` | Tank Bot 刷新间隔 Tick 数 |
| `l4d2_bot_ticks_survivor` | `2` | 生还者 Bot（SurvivorBot）刷新间隔 Tick 数 |
| `sm_l4d2_bot_perf_status` | *(命令)* | 打印防崩拦截、Steam 详情节流、实体扫描跳过与分兵种调度器命中统计 |
