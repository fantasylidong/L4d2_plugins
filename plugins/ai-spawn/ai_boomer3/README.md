# [ANNE-AI-05] Anne 3.0 Boomer 路径连跳与喷吐选位 AI (`ai_boomer3`)

> **定位**：基于 Actions 与 PathFollower 路径快照的第三代 Boomer AI：支持高台空投切入、视线规避、旋转多目标喷吐覆盖与连跳推进。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-05` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_boomer3`） |
| **当前版本** | `3.0.15` |
| **作者 / 来源** | 夜羽真白, AnneHappy (morzlee) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1)` |
| **关联模块** | `ANNE-EXT-02` · `ANNE-EXT-04` · `ANNE-AI-02` · `ANNE-AI-23` · `ANNE-GP-25` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-05-ai_boomer3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-05-ai_boomer3.zip) |
| **预编译二进制 (`ai_boomer_3.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_boomer_3.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_boomer3/ai_boomer_3.smx) |
| **插件源码 (`ai_boomer_3.sp`)** | 代码审阅或二次开发 | [`ai_boomer_3.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_boomer3/ai_boomer_3.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 NextBot/Actions 状态机特感 AI 系列**（需搭配 [`ANNE-EXT-04 actions_anne`](../../../extensions/actions_anne/README.md)，推荐同装 [`ANNE-EXT-02 anne_nextbot`](../../../extensions/anne_nextbot/README.md)）；若服务器不安装自定义 C++ `actions` 扩展，请改选 `ANNE-AI-19..27` 轻量纯 SourcePawn 系列（**同一兵种切勿 3.0 与 2.0 同时加载**）。

- **PathFollower 路径连跳与空投突袭**：接入 `anne_nextbot` 路径段快照（无扩展自动回退），在拐角与高差坠落前精准起跳切入人群，并在喷吐瞬间动态扫掠视角覆盖多名生还者。
- **与真人喷吐判定插件自由组合**：可搭配 `ANNE-GP-25 (boomer_human_vomit)` 与 `ANNE-EXT-01 (anne_fixes)` 呕吐穿透倒地胆汁目标，或在不装 `actions` 扩展时换用轻量版 [`ANNE-AI-23 ai_boomer_2`](../ai_boomer_2/README.md)。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-05-ai_boomer3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-05-ai_boomer3.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_boomer_3.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_boomer_3`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_BoomerBhop` | `"1"` | 是否开启 Boomer 连跳 |
| `ai_BoomerBhopSpeed` | `"150.0"` | Boomer 连跳推力, 落地后紧接着再起跳时追加, 从跑动直接起跳的第一跳按 ai_BoomerBhopFirstHopRatio 折算 |
| `ai_BoomerBhopFirstHopRatio` | `"0.8"` | 从跑动直接起跳的第一跳可拿到的推力比例, 0.0=不加推力, 1.0=与落地跳相同 (旧行为) |
| `ai_BoomerBhopMaxSpeed` | `"1000.0"` | Boomer 连跳的最大水平速度, 0=不限制 |
| `ai_BoomerBhopStartDistance` | `"2500.0"` | Boomer 距离最近生还者多远时开始连跳 |
| `ai_BoomerJumpVomit` | `"0"` | 是否允许 Boomer 已在空中时主动喷吐；不额外强制起跳，原连跳逻辑照常 |
| `ai_boomer3_path_bhop` | `"1"` | 是否优先使用 anne_nextbot 路径前视连跳 |
| `ai_boomer3_path_lookahead_depth` | `"5"` | 路径连跳最大前视节点数 |
| `ai_boomer3_path_lane_offset` | `"10.0"` | 路径连跳的最大稳定侧向分流距离 |
| `ai_BoomerUpVision` | `"1"` | Boomer 喷吐时是否上抬视角 |
| `ai_BoomerTurnVision` | `"1"` | Boomer 喷吐时是否旋转视角 |
| `ai_BoomerForceBile` | `"0"` | 保留兼容旧配置（已废弃，不再强制给生还者刷胆汁状态） |
| `ai_BoomerBileFindRange` | `"300"` | 在这个距离内有被控或倒地的生还 Boomer 会优先攻击，0 = 禁用 |
| `ai_BoomerTurnInterval` | `"15"` | ai_BoomerSprayTurnRate = 0 且关闭自动计算时，按 30 tick 折算每个目标的停留帧数 |
| `ai_BoomerDegreeForceBile` | `"0"` | 保留兼容旧配置（已废弃，不再强制给生还者刷胆汁状态） |
| `ai_BoomerAutoFrame` | `"1"` | ai_BoomerSprayTurnRate = 0 时是否按夹角自动计算停留时间 |
| `ai_BoomerSprayTurnRate` | `"120.0"` | 喷吐时每秒最多转多少度（按 tick 时间步进），像真人一样依次扫过目标；0 = 直接对准 |
| `ai_boomer3_action_reflex` | `"1"` | 启用原生 Actions OnShoved/OnStuck 事件反射（被推拉距变向与受卡脱困，无 actions.ext 自动降级） |
