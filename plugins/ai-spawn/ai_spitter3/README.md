# [ANNE-AI-06] Anne 3.0 Spitter 弹道抛物线与被控协同喷吐 AI (`ai_spitter3`)

> **定位**：基于 Actions 与抛物线弹道解算的第三代 Spitter AI：优先集火被控生还者、支持超远掩体后高抛酸液弧线投射与吐后战术撤退。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-06` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_spitter3`） |
| **当前版本** | `3.0.14` |
| **作者 / 来源** | 夜羽真白, AnneHappy (morzlee) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1)`、`ANNE-EXT-03 (anne_spawn_accel)` |
| **关联模块** | `ANNE-EXT-02` · `ANNE-EXT-04` · `ANNE-AI-02` · `ANNE-AI-24` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-06-ai_spitter3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-06-ai_spitter3.zip) |
| **预编译二进制 (`ai_spitter_3.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_spitter_3.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_spitter3/ai_spitter_3.smx) |
| **插件源码 (`ai_spitter_3.sp`)** | 代码审阅或二次开发 | [`ai_spitter_3.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_spitter3/ai_spitter_3.sp) |
| **配套 GameData (`anne_ai_spitter_arc.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`anne_ai_spitter_arc.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_ai_spitter_arc.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 NextBot/Actions 状态机特感 AI 系列**（需搭配 [`ANNE-EXT-04 actions_anne`](../../../extensions/actions_anne/README.md)，推荐同装 [`ANNE-EXT-02 anne_nextbot`](../../../extensions/anne_nextbot/README.md)）；若服务器不安装自定义 C++ `actions` 扩展，请改选 `ANNE-AI-19..27` 轻量纯 SourcePawn 系列（**同一兵种切勿 3.0 与 2.0 同时加载**）。

- **高抛酸液弹道解算（`anne_ai_spitter_arc`）**：结合重力与初速度反推无直射视线时的抛物线仰角，可在矮墙/车辆掩体后精准将酸液投射到被控或狭窄通道内的生还者脚下。
- **被控目标集火优先级与撤退**：联动 `anne_ai_blackboard` 优先对被 Charger/Hunter/Smoker/Jockey 控制的生还者吐痰，进入冷却期后自动借助伏击点隐藏存留。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-06-ai_spitter3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-06-ai_spitter3.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_spitter_3.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_spitter_3`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_SpitterBhop` | `"1"` | 是否开启 Spitter 连跳功能 |
| `ai_SpitterBhopSpeed` | `"100"` | Spitter 连跳推力, 落地后紧接着再起跳时追加, 从跑动直接起跳的第一跳按 ai_SpitterBhopFirstHopRatio 折算 |
| `ai_SpitterBhopFirstHopRatio` | `"0.8"` | 从跑动直接起跳的第一跳可拿到的推力比例, 0.0=不加推力, 1.0=与落地跳相同 (旧行为) |
| `ai_SpitterBhopMaxSpeed` | `"1000.0"` | Spitter 连跳的最大水平速度, 0=不限制 |
| `ai_SpitterBhopStartDistance` | `"2500.0"` | Spitter 距离最近生还者多远时开始连跳 |
| `ai_spitter3_path_bhop` | `"1"` | 是否优先使用 anne_nextbot 路径前视连跳 |
| `ai_spitter3_path_lookahead_depth` | `"6"` | 路径连跳最大前视节点数 |
| `ai_spitter3_path_lane_offset` | `"12.0"` | 路径连跳的最大稳定侧向分流距离 |
| `ai_SpitterTarget` | `"3"` | Spitter 目标选择：1=默认 2=最近 3=被控优先，否则第一个生还 4=人多处 |
| `ai_SpitterPinnedPr` | `"6,3,1,5"` | 被控目标优先级（被控特感编号，逗号分隔） |
| `ai_SpiiterDieAfterSpit` | `"0"` | 是否开启 Spitter 吐完痰后处死功能 |
| `ai_spitter3_air_spit` | `"0"` | 是否允许 AI Spitter 空中吐痰, 0=禁止, 1=允许 |
| `ai_spitter3_hold_for_control` | `"1"` | 目标还能自由走动、且有控制类特感正扑向他时, 是否先等对方控住再吐 (最多 2 秒, 自身危险时不等) |
| `ai_spitter3_ballistic_arc` | `"1"` | 是否对 AI Spitter 起手锁定的目标启用有限预判和抛物线越障（单发、原始冷却） |
