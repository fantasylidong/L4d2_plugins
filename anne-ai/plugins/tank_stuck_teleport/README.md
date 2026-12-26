# [ANNE-AI-12] Tank 卡死检测与无视野前压安全传送 (`tank_stuck_teleport`)

> **定位**：跨帧切片式 Tank 卡死/掉队监测与智能暗处前压传送系统，支持接入 anne_spawn_accel O(1) 可见性与落点安全加速，杜绝单帧百次射线卡顿。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-12` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/tank_stuck_teleport`） |
| **当前版本** | `2.4.2` |
| **作者 / 来源** | 东 (fantasylidong), 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-01 (anne_spawn_accel >= 1.7.2，替代单帧暴搜 Trace + A*，缺失时自动回退跨帧切片 SP 射线)` |
| **关联模块** | `ANNE-EXT-01` · `ANNE-AI-03` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-12-tank_stuck_teleport.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-12-tank_stuck_teleport.zip) |
| **预编译二进制 (`l4d2_Anne_stuck_tank_teleport.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_Anne_stuck_tank_teleport.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/tank_stuck_teleport/l4d2_Anne_stuck_tank_teleport.smx) |
| **插件源码 (`l4d2_Anne_stuck_tank_teleport.sp`)** | 代码审阅或二次开发 | [`l4d2_Anne_stuck_tank_teleport.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/tank_stuck_teleport/l4d2_Anne_stuck_tank_teleport.sp) |
| **配套翻译文件 (`l4d2_Anne_stuck_tank_teleport.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`l4d2_Anne_stuck_tank_teleport.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_Anne_stuck_tank_teleport.phrases.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **跨帧切片零卡顿找点状态机**：当 AI Tank 因三方图复杂地形卡住或距生还者过远长期无进展时，分帧检索生还者前方不可见可达 Nav 候选点并验证 Hull 防卡模安全后执行传送。
- **原生 C++ 加速无缝对接**：若服务器已安装 `ANNE-EXT-01 (anne_spawn_accel)`，自动启用 `AnneSpawn_IsAreaCompletelyVisible` + `AnneSpawn_TestPointSafetyEx` + `AnneSpawn_PathExists` 高速通道；未安装时自动走纯 SourcePawn 跨帧回退。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-12-tank_stuck_teleport.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-12-tank_stuck_teleport.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d2_Anne_stuck_tank_teleport.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d2_Anne_stuck_tank_teleport`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `l4d2_astt_enable` | `"1"` | Enable plugin (1/0) |
| `l4d2_astt_stuck_check_interval` | `"3"` | Tank stuck check interval (sec) |
| `l4d2_astt_non_stuck_radius` | `"20"` | Movement < this within interval counts as stuck |
| `l4d2_astt_rusher_punish` | `"1"` | Punish rusher by teleporting tank (1/0) |
| `l4d2_astt_rusher_dist` | `"2800"` | Distance to nearest tank considered as rusher |
| `l4d2_astt_rusher_checks` | `"6"` | Checks before confirming rusher |
| `l4d2_astt_rusher_interval` | `"3"` | Rusher check interval (sec) |
| `l4d2_astt_rusher_minplayers` | `"2"` | Min alive survivors to enable rusher rule |
| `l4d2_astt_block_checkpoint` | `"1"` | Disallow teleporting into CHECKPOINT nav (1/0) |
| `l4d2_astt_door_threshold` | `"1000"` | If survivor↔saferoom distance <= this, teleport to DOOR; else NEAR (units) |
| `l4d2_astt_debug` | `"0"` | Debug prints (1/0) |
