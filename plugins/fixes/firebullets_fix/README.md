# [ANNE-FIX-25] 生还者开火射线起点滞后 1-Tick 修复 (`firebullets_fix`)

> 一句话定位：修复 Source 引擎在 `OnPlayerRunCmd` 移动更新后才结算武器开火、导致服务端 `Weapon_ShootPosition` 比客户端准星开火瞬间的真实眼睛坐标滞后 1 Tick 的底层射击判定偏差；内置对原生拓展 [`ANNE-EXT-01` (`anne_fixes`)](../../../extensions/anne_fixes/README.md) 的自动检测与零开销热让权机制。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-25` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/firebullets_fix`） |
| **插件文件名** | `firebulletsfix.sp` → `firebulletsfix.smx` |
| **当前版本** | `1.0.3` |
| **作者 / 来源** | xutaxkamay, Krevik, HarryPotter · AnneHappy 原生扩展热让权版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks` |
| **可选原生接管扩展** | [`ANNE-EXT-01` (`anne_fixes`)](../../../extensions/anne_fixes/README.md)（激活时本插件自动摘除全部 DHooks 钩子让权） |
| **配套 GameData** | [`gamedata/firebulletsfix.games.txt`](../../../gamedata/firebulletsfix.games.txt)（含 Linux & Windows `Weapon_ShootPosition` 虚表偏移） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与双端 `gamedata/firebulletsfix.games.txt`，解压至 `left4dead2/`） | [`ANNE-FIX-25-firebullets_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-25-firebullets_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`firebulletsfix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/firebullets_fix/firebulletsfix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`firebulletsfix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/firebullets_fix/firebulletsfix.sp) |
| **配套 GameData (`.txt` Raw)** | 必装虚表偏移配置（放入 `addons/sourcemod/gamedata/`） | [`firebulletsfix.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/firebulletsfix.games.txt) |

## 核心功能与原生拓展自动让权说明

### 1. 射击起点 1-Tick 错位修复原理
在原版 Source 引擎服务端帧循环中，玩家当前 Tick 的移动（`PlayerMove`）先更新了玩家坐标，随后才执行武器 `ItemPostFrame` 发射子弹射线（`FireBullets` 调用 `Weapon_ShootPosition`），而客户端本地预测是在本帧移动前的旧坐标发出射线。在高移速跑射、跳射或急停甩狙空爆 Hunter 时，这 1 Tick 的眼睛坐标差会导致明显的“客户端明明爆头飙血、服务端却判擦肩未命中”。本插件在 `OnPlayerRunCmd` 阶段预先缓存移动前的 `Weapon_ShootPosition` 并在开火时覆写返回值（且严格限定仅对生还者团队 `Team 2` 生效，避免干扰 Tank 拍铁物体物理判定）。

### 2. 与 `ANNE-EXT-01` (`anne_fixes`) 的自动让权机制（Automatic Yield）
> [!IMPORTANT]
> 本插件已与原生 C++ 拓展 **[`ANNE-EXT-01` `anne_fixes`](../../../extensions/anne_fixes/README.md)** 深度集成，支持热插拔自动让权：
> - **C++ 原生接管零开销**：当服务器加载了 `anne_fixes` 拓展时，本插件在 `OnPluginStart` / `OnAllPluginsLoaded` / `OnLibraryAdded` 中通过 `AnneFixes_SetModulePlugin(AnneFixesModule_FireBullets, true)` 激活拓展的 C++ 原生 `FireBullets` 模块，并**立即调用 `DynamicHook.RemoveHook` 移除所有真人客户端上的 `Weapon_ShootPosition` DHooks 钩子，同时跳过 `OnPlayerRunCmd` 内的 SDKCall**，彻底消除每名玩家每帧（100Hz）的跨 SourcePawn 虚拟机调用开销！
> - **动态回退保护**：通过 `AnneFixes_OnModuleStateChanged` 与 `OnLibraryRemoved` 双向监听；若未安装 `anne_fixes` 拓展或管理员在控制台手动关闭了拓展的 `FireBullets` 子模块，本插件会自动为在线真人玩家无缝恢复 `DHooks` 钩子。

## 安装方法

1. 确保服务器已启用 `DHooks` 扩展（强烈推荐搭配 [`ANNE-EXT-01` `anne_fixes`](../../../extensions/anne_fixes/README.md) 获得最高性能）。
2. 下载 [`ANNE-FIX-25-firebullets_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-25-firebullets_fix.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load firebulletsfix`。

## 核心参数与指令（ConVars & Commands）

> 本插件自身无独立 ConVar 或命令（加载即自动生效）；若同时安装了 `ANNE-EXT-01` (`anne_fixes`)，可通过拓展的 `sm_anne_fixes_status` 查看 `FireBullets` 原生接管状态。
