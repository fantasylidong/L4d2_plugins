# [ANNE-FIX-16] SurvivorBot::IsReachable 空指针崩服防护 (`isreachable_detour`)

> 一句话定位：修复 Linux L4D2 服务端著名的 Valve 原版引擎空指针崩溃（`ValveSoftware/Source-1-Games#3432`：`SurvivorBot::IsReachable(CBaseEntity *)` 传入 `NULL` 解引用引发 `SIGSEGV`）；内置与原生拓展 [`ANNE-EXT-02` (`anne_nextbot`)](../../../extensions/anne_nextbot/README.md) 的双向动态热让权机制。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-16` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/isreachable_detour`） |
| **插件文件名** | `IsReachable_Detour.sp` → `IsReachable_Detour.smx` |
| **当前版本** | `1.1` |
| **作者 / 来源** | Dragokas · AnneHappy 原生扩展热让权协同增强版 |
| **编译平台** | **仅 Linux (`Linux x86 SRCDS`)** · 针对 Linux `server_srv.so` 符号 Detour \| `spcomp64 1.12.0.7263` |
| **必需依赖** | `dhooks` |
| **可选原生接管扩展** | [`ANNE-EXT-02` (`anne_nextbot`)](../../../extensions/anne_nextbot/README.md)（激活时本插件自动摘除 DHooks 钩子让权） |
| **配套 GameData** | [`gamedata/IsReachable_Detour.txt`](../../../gamedata/IsReachable_Detour.txt)（Linux `@_ZNK11SurvivorBot11IsReachableEP11CBaseEntity`） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata/IsReachable_Detour.txt`，解压至 Linux 服 `left4dead2/`） | [`ANNE-FIX-16-isreachable_detour.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-16-isreachable_detour.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`IsReachable_Detour.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/isreachable_detour/IsReachable_Detour.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`IsReachable_Detour.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/isreachable_detour/IsReachable_Detour.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名文件（放入 `addons/sourcemod/gamedata/`） | [`IsReachable_Detour.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/IsReachable_Detour.txt) |

## 核心功能与原生拓展自动让权说明

### 1. 引擎崩溃根因与拦截原理
在 Linux `server_srv.so` 中，生还者 Bot 寻路与拾取/救援可达性检查调用 `SurvivorBot::IsReachable(CBaseEntity *target)` 前，当句柄解析失败（例如目标实体同帧刚被销毁或 `EHANDLE` 序号失效）时，`v10` 为 `NULL (0)`，但调用方漏写了 `if (v10 != NULL)` 判空直接调入函数内部解引用，在多特高实体吞吐房间中极易引发瞬时崩服。本插件在 `IsReachable` 入口检测 `ptr == 0` 时直接返回 `0` 并 `MRES_Supercede` 阻止崩溃。

### 2. 与 `ANNE-EXT-02` (`anne_nextbot`) 的自动让权机制（Automatic Yield）
> [!IMPORTANT]
> 本插件已与原生 C++ 拓展 **[`ANNE-EXT-02` `anne_nextbot`](../../../extensions/anne_nextbot/README.md)** 实现无缝双向协同，**两者同时安装完全安全，绝不产生双层 Detour 叠加冲突或跨虚拟机开销**：
> - **自动让权（Yield to C++）**：当检测到 `anne_nextbot` 拓展已加载且 `AnneNextBot_IsReachableFixActive()` 返回 `true`（受 `anne_nextbot_isreachable_fix 1` 控制）时，本插件会立即调用 `DHookDisableDetour` 彻底卸载自身 SourcePawn 层 Detour，由 C++ 原生拓展以零跨 VM 开销接管防护。
> - **帧级无竞态回退（Fallback Restoration）**：本插件监听 `OnLibraryAdded` / `OnLibraryRemoved` 以及 `anne_nextbot_isreachable_fix` ConVar 变更。若运行时关闭了 `anne_nextbot_isreachable_fix` 或未安装 `anne_nextbot` 拓展，插件会在下一帧安全衔接并自动重新挂载 `DHooks` 防崩钩子。

## 安装方法

1. 确保 Linux 服务器已启用 `DHooks` 扩展。
2. 下载 [`ANNE-FIX-16-isreachable_detour.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-16-isreachable_detour.zip) 解压覆盖至 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load IsReachable_Detour`。

## 核心参数与指令（ConVars & Commands）

> 本插件自身无独立 ConVar 或命令（开箱即自动生效）；当服务器同时安装了 `ANNE-EXT-02` (`anne_nextbot`) 时，自动跟随拓展的 `anne_nextbot_isreachable_fix` 状态动态让权或接管。
