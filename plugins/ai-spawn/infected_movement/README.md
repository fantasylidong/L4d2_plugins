# [ANNE-AI-28] 特感释放技能期间移动自由度增强 (`infected_movement`)

> **定位**：允许 Smoker 出舌拖拽、Boomer 呕吐、Spitter 吐酸期间按配置保持一定移动与跳跃能力，提升 AI 与真人特感存活及操作上限。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-28` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/infected_movement`） |
| **当前版本** | `1.9` |
| **作者 / 来源** | SilverShot (AnneHappy 调优适配) · 社区二改 / Anne 深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-05` · `ANNE-AI-06` · `ANNE-AI-07` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-28-infected_movement.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-28-infected_movement.zip) |
| **预编译二进制 (`l4d_infected_movement.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_infected_movement.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/infected_movement/l4d_infected_movement.smx) |
| **插件源码 (`l4d_infected_movement.sp`)** | 代码审阅或二次开发 | [`l4d_infected_movement.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/infected_movement/l4d_infected_movement.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **技能释放期摆脱原地定身**：支持按特感兵种与真人/AI 分别控制出舌、喷吐期间的移速比例，无论是搭配 3.0 还是 2.0 特感 AI 均可独立选装。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-28-infected_movement.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-28-infected_movement.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d_infected_movement.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d_infected_movement`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `l4d_infected_movement_allow` | `"3"` | 0=Plugin off, 1=Allow players only, 2=Allow bots only, 3=Both. |
| `l4d_infected_movement_modes` | `""` | Turn on the plugin in these game modes, separate by commas (no spaces). (Empty = all). |
| `l4d_infected_movement_modes_off` | `""` | Turn off the plugin in these game modes, separate by commas (no spaces). (Empty = none). |
| `l4d_infected_movement_modes_tog` | `"0"` | Turn on the plugin in these game modes. 0=All, 1=Coop, 2=Survival, 4=Versus, 8=Scavenge. Add numbers together. |
| `l4d_infected_movement_bots` | `"2"` | These Special Infected bots can use: 1=Smoker, 2=Spitter, 4=Tank, 7=All. Add numbers together. |
| `l4d_infected_movement_smoker` | `"2"` | 0=Only on shooting. 1=Smokers can move while pulling someone. 2=Smokers can also move when someone is hanging from the tongue. |
| `l4d_infected_movement_speed_smoker` | `"250"` | How fast can Smokers move while using their ability. |
| `l4d_infected_movement_speed_tank` | `"210"` | How fast can Tanks move while using their ability. |
| `l4d_infected_movement_speed_spitter` | `"250"` | How fast can Spitters move while using their ability. |
| `l4d_infected_movement_type` | `"2"` | These Special Infected players can use: 1=Smoker, 2=Spitter, 4=Tank, 7=All. Add numbers together. |
