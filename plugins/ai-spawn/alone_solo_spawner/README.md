# [ANNE-AI-32] 单人多特挑战模式独立刷特器 (Alone Solo Spawner) (`alone_solo_spawner`)

> **定位**：面向「单人装逼 / 单通多特」模式的专属刷特控制器，针对单人生还者视野、安全距离与被控解围节奏专门调优。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-32` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/alone_solo_spawner`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | Caibiii, 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-01` · `ANNE-AI-30` · `ANNE-AI-31` · `ANNE-GP-29` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-32-alone_solo_spawner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-32-alone_solo_spawner.zip) |
| **预编译二进制 (`Alone.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`Alone.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/alone_solo_spawner/Alone.smx) |
| **插件源码 (`Alone.sp`)** | 代码审阅或二次开发 | [`Alone.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/alone_solo_spawner/Alone.sp) |
| **配套 GameData (`anne_si_spawn.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`anne_si_spawn.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_si_spawn.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **特色突变刷特模式**（全牛 / 1vHT / 单人多特）：每个独立刷特器单独接管特感生成队列，启用独立刷特器（`ANNE-AI-30..32`）时请勿与常规 `ANNE-AI-01 (infected_control)` 同时加载。

- **单人挑战专属刷点距离控制**：针对 1 名真人生还者无队友互救场景优化刷点最小/最大距离与波次节奏，可配合 `ANNE-GP-29 (1vai_training)` 被控扣血自动解控体验流畅单通。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-32-alone_solo_spawner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-32-alone_solo_spawner.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `Alone.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load Alone`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_startspawn` | *(管理员命令)* | 管理员重置刷特时钟 |
| `inf_SpawnDistanceMin` | `"600.0"` | 特感复活离生还者最近的距离限制 |
| `inf_SpawnDistanceMax` | `"1500.0"` | 特感复活离生还者最远的距离限制 |
| `inf_TeleportSi` | `"1"` | 是否开启特感距离生还者一定距离将其传送至生还者周围 |
| `inf_TeleportDistance` | `"600.0"` | 特感传送区域的复活大小 |
| `inf_TeleportCheckTime` | `"5"` | 特感几秒后没被看到开始传送 |
| `l4d_infected_limit` | `"6"` | 一次刷出多少特感 |
| `versus_special_respawn_interval` | `"16.0"` | 对抗模式下刷特时间控制 |
