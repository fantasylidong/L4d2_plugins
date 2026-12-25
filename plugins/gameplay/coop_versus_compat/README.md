# [ANNE-GP-32] 纯战役三方图对抗机关实体兼容层 (`coop_versus_compat`)

> **一句话定位**：在不伪造引擎游戏模式、不干扰其他插件模式检测的前提下，于地图 `EntityLump` 载入阶段自动把纯战役三方图的 `info_gamemode` 机关连接（`OnCoop` / `OnCoopPostIO`）无损重映射至对抗阶段（`OnVersus` / `OnVersusPostIO`）。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-32` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/coop_versus_compat`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`Anne`) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | SourceMod 1.12 内置 `EntityLump`、`l4d2_source_keyvalues` 扩展、配套 `gamedata/l4d2_map_vote.txt` |
| **可选联动** | 三方图章节投票注入插件（自动识别 `AnneHappyInjected` 标记）· [`ANNE-GP-33` 对抗引擎单回合战役化模式 (`versus_coop_mode`)](../versus_coop_mode/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、双端 `l4d2_map_vote.txt` 与地图覆盖配置模板，解压至 `left4dead2/` 即可） | [`ANNE-GP-32-coop_versus_compat.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-32-coop_versus_compat.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_coop_versus_compat.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/coop_versus_compat/l4d2_coop_versus_compat.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_coop_versus_compat.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/coop_versus_compat/l4d2_coop_versus_compat.sp) |
| **GameData 签名 (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/`（提供双端 `g_pMatchExtL4D` 地址） | [`l4d2_map_vote.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_map_vote.txt) |
| **地图覆盖配置 (`.cfg` Raw)** | 放入 `addons/sourcemod/configs/`（支持按单章 BSP 名强制开启 `1` 或排除 `0`） | [`l4d2_coop_versus_compat.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/l4d2_coop_versus_compat.cfg) |

---

## 三、核心功能与架构边界说明

大量优秀第三方战役地图只编写了 `info_gamemode` 的 `OnCoop` / `OnCoopPostIO` 机关输出；当服务器在 `mp_gamemode=versus`（对抗或内鬼对抗模式）下加载这些地图时，开门、刷路障、电梯或剧情触发器会因未接在 `OnVersus` 上而彻底卡关。本插件以最小侵入原则解决该问题：

1. **基于 `MatchExtL4D::GetAllMissions` 的精准纯战役图识别**：
   - 在 `OnMapInit` 阶段直接读取引擎 `g_pMatchExtL4D` 注册表：
     - **官方内置地图（`builtin=1`）**与**自带原生 `modes/versus` 章节列表的三方地图**一律自动跳过，绝不误改原生对抗机关。
     - 自动识别地图投票插件动态注入对抗列表时打上的 `AnneHappyInjected` 标记，将其正确判定为“纯战役三方图”并自动启用适配。
2. **字节级无损 `EntityLump` 阶段替换**：
   - 遍历 `EntityLump` 中的 `info_gamemode` 实体，仅在存在非空 `OnCoop`（或 `OnCoopPostIO`）输出时，先清理同阶段原有的 `OnVersus`（或 `OnVersusPostIO`），再将 `OnCoop*` 键名原位更新为 `OnVersus*`（完整保留目标、输入、参数、延迟、触发次数及逗号/`ESC` 分隔符）。
   - **不主动调用 `FireEntityOutput("OnCoop")`、不伪造 Director/VScript 游戏模式**：避免干扰其他依赖 `OnCoop` 或 `mp_gamemode` 判断当前模式的 SourceMod 插件。
3. **单章精细覆写与边界提示**：
   - 可在 `configs/l4d2_coop_versus_compat.cfg` 中按章节 BSP 名单独指定 `"1"`（强制改写）、`"0"`（排除，例如已用 Stripper 手写合并补丁的地图）或 `"auto"`（默认自动判断）。
   - 注意：`OnMapInit` 仅在地图加载时执行，修改开关或配置文件后必须通过 `changelevel` 重新载图生效。

---

## 四、安装步骤

1. 确保服务器运行 `SourceMod >= 1.12` 且已安装 `l4d2_source_keyvalues` 扩展。
2. 下载 [`ANNE-GP-32-coop_versus_compat.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-32-coop_versus_compat.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 切换一次地图（`changelevel`）使 `OnMapInit` 生效，可通过服务端控制台执行 `sm_coop_versus_status` 核验当前地图改写统计。

---

## 五、参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_coop_versus_compat` | `1` | 是否在 `mp_gamemode=versus` 载图时自动适配纯战役三方图的 `info_gamemode` 输出（修改后在下一次载图生效） |
| `sm_coop_versus_status` | *(服务端控制台 / RCON 指令)* | 打印当前地图加载时的兼容判定结果以及已改写的 `info_gamemode` 实体数与输出连接数 |
