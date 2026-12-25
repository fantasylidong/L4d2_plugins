# [ANNE-AI-09] Anne 3.0 Jockey 节奏晃点与跳跃骑乘 AI (`ai_jockey2`)

> **定位**：基于 Actions 状态机的第三代主力 Jockey AI：修复影响真人特感手感问题，支持视线防抖绕侧、高低差跳扑骑乘与被推硬直后节奏重整。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-09` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_jockey2`） |
| **当前版本** | `2026.12.20.1` |
| **作者 / 来源** | Breezy, High Cookie, Standalone, cravenge, Harry, Sorallll, PaimonQwQ, 夜羽真白, AnneHappy · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1)` |
| **关联模块** | `ANNE-EXT-01` · `ANNE-EXT-02` · `ANNE-EXT-04` · `ANNE-AI-02` · `ANNE-AI-27` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-09-ai_jockey2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-09-ai_jockey2.zip) |
| **预编译二进制 (`ai_jockey_2.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_jockey_2.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_jockey2/ai_jockey_2.smx) |
| **插件源码 (`ai_jockey_2.sp`)** | 代码审阅或二次开发 | [`ai_jockey_2.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_jockey2/ai_jockey_2.sp) |
| **配套 GameData (`l4d2_si_ability.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_si_ability.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_si_ability.txt) |
| **配套 GameData (`l4d2_ai_charger3.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_ai_charger3.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ai_charger3.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 NextBot/Actions 状态机特感 AI 系列**（需搭配 [`ANNE-EXT-04 actions_anne`](../../../extensions/actions_anne/README.md)，推荐同装 [`ANNE-EXT-02 anne_nextbot`](../../../extensions/anne_nextbot/README.md)）；若服务器不安装自定义 C++ `actions` 扩展，请改选 `ANNE-AI-19..27` 轻量纯 SourcePawn 系列（**同一兵种切勿 3.0 与 2.0 同时加载**）。

- **严格隔离真人特感与 AI Bot**：仅接管 AI Jockey 状态机与能力冷却，绝不污染内鬼或对抗模式下真人玩家操控 Jockey 的按键与跳跃手感。
- **视线防抖变向与协同控场**：内置 `ai_watch_debounce.inc` 评估生还者注视时长，避免机械直冲吃推；骑乘成功后优先将目标向后方/危险区拖拽。无 `actions` 扩展环境可选用 [`ANNE-AI-27 ai_jockey_classic`](../ai_jockey_classic/README.md)。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-09-ai_jockey2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-09-ai_jockey2.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_jockey_2.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_jockey_2`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_JockeyBhopSpeed` | `"80.0"` | Jockey 连跳的速度 |
| `ai_JockeyStartHopDistance` | `"800"` | Jockey 距离生还者多少距离开始主动连跳 |
| `ai_JockeyStumbleRadius` | `"50"` | Jockey 骑到人后会对多少范围内的生还者产生硬直效果 |
| `ai_JockeySpecialJumpAngle` | `"60"` | 当目标正在看着 Jockey 并与其处于这个角度之内，Jockey 会尝试骗推 |
| `ai_JockeySpecialJumpChance` | `"60"` | Jockey 每轮接近同一目标时执行骗推的概率 |
| `ai_jockeyNoActionChance` | `"20,20,60"` | Jockey 执行以下行为的概率（冻结行动 [时间 0 - FREEZE_MAX_TIME 秒随机]，向后跳，高跳）逗号分割 |
| `ai_JockeyAllowInterControl` | `"0"` | Jockey 优先找被这些特感控制的生还者，抢控或补控（不想要这个功能可以设置为 0） |
| `ai_JockeyBackVision` | `"50"` | Jockey 在空中时将会以这个概率向当前视角反方向看 |
| `ai_JockeyShovedCooldown` | `"3.0"` | Jockey 被推后多少秒内禁止再次扑跳（对齐对抗规则中被推 Jockey 的 jumpcap 封锁标准时长） |
| `ai_jockey_action_reflex` | `"1"` | 启用原生 Actions OnShoved/OnStuck 事件反射（被推拉距变向与受卡脱困，无 actions.ext 自动降级） |
| `ai_jockey_action_bait` | `"1"` | 启用原生 Actions 子状态机 AnneJockeyBait 替代骗推 MOVETYPE_NONE 冻结（0 或无 actions.ext 回退原逻辑） |
