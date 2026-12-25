# [ANNE-AI-31] 1vHT 纯 Hunter 挑战模式独立刷特器 (`all_hunter_spawner`)

> **定位**：「1vHT」纯 Hunter 空爆练习与挑战模式专属独立刷特器：全量刷新高机动 Hunter 波次，避免混合模式少特与队列干扰。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-31` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/all_hunter_spawner`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | Caibiii, 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-08` · `ANNE-AI-26` · `ANNE-AI-30` · `ANNE-AI-32` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-31-all_hunter_spawner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-31-all_hunter_spawner.zip) |
| **预编译二进制 (`hunters.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`hunters.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/all_hunter_spawner/hunters.smx) |
| **插件源码 (`hunters.sp`)** | 代码审阅或二次开发 | [`hunters.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/all_hunter_spawner/hunters.sp) |
| **配套 GameData (`anne_si_spawn.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`anne_si_spawn.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_si_spawn.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **特色突变刷特模式**（全牛 / 1vHT / 单人多特）：每个独立刷特器单独接管特感生成队列，启用独立刷特器（`ANNE-AI-30..32`）时请勿与常规 `ANNE-AI-01 (infected_control)` 同时加载。

- **纯正 1vHT 空爆训练场刷特核心**：搭配 [`ANNE-AI-08 ai_hunter2`](../ai_hunter2/README.md) 或 [`ANNE-AI-26 ai_hunter_classic`](../ai_hunter_classic/README.md) 以及 `ANNE-GP-29 (1vai_training)` 秒解起身即可组建标准 1vHT 挑战服。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-31-all_hunter_spawner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-31-all_hunter_spawner.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `hunters.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load hunters`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_startspawn` | *(管理员命令)* | 管理员重置刷特时钟 |
| `inf_SpawnDistanceMin` | `"600.0"` | 特感复活离生还者最近的距离限制 |
| `inf_SpawnDistanceMax` | `"1500.0"` | 特感复活离生还者最远的距离限制 |
| `inf_TeleportSi` | `"1"` | 是否开启特感距离生还者一定距离将其传送至生还者周围 |
| `inf_TeleportCheckTime` | `"5"` | 特感几秒后没被看到开始传送 |
| `inf_TeleportDistance` | `"600.0"` | 特感传送区域的复活大小 |
| `l4d_infected_limit` | `"6"` | 一次刷出多少特感 |
| `versus_special_respawn_interval` | `"16.0"` | 对抗模式下刷特时间控制 |
