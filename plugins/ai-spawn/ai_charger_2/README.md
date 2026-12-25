# [ANNE-AI-22] HardSI 2.0 轻量 Charger 连跳与预判冲锋 AI (`ai_charger_2`)

> **定位**：无需 C++ actions 扩展的第二代轻量 Charger AI：支持路径连跳拉近、血量阈值延后冲锋、准星闪避与转向微调。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-22` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_charger_2`） |
| **当前版本** | `2.0` |
| **作者 / 来源** | 夜羽真白 · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-04` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-22-ai_charger_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-22-ai_charger_2.zip) |
| **预编译二进制 (`ai_charger_2.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_charger_2.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_charger_2/ai_charger_2.smx) |
| **插件源码 (`ai_charger_2.sp`)** | 代码审阅或二次开发 | [`ai_charger_2.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_charger_2/ai_charger_2.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **纯 SourcePawn 跨平台即插即用**：无需 `actions` 扩展与额外 GameData，适合轻量服单独强化 AI Charger 冲锋命中率与连跳切入能力（与 `ANNE-AI-04 ai_charger3` 二选一加载）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-22-ai_charger_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-22-ai_charger_2.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_charger_2.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_charger_2`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_ChargerBhop` | `"1"` | 是否开启 Charger 连跳 |
| `ai_ChagrerBhopSpeed` | `"90.0"` | Charger 连跳速度 |
| `ai_ChargerChargeDistance` | `"250.0"` | Charger 只能在与目标小于这一距离时冲锋 |
| `ai_ChargerExtraTargetDistance` | `"0,350"` | Charger 会在这一范围内寻找其他有效的目标（中间用逗号隔开，不要有空格） |
| `ai_ChargerAimOffset` | `"30.0"` | 目标的瞄准水平与 Charger 处在这一范围内，Charger 不会冲锋 |
| `ai_ChargerMeleeAvoid` | `"1"` | 是否开启 Charger 近战回避 |
| `ai_ChargerMeleeDamage` | `"350"` | Charger 血量小于这个值，将不会直接冲锋拿着近战的生还者 |
| `ai_ChargerTarget` | `"1"` | Charger目标选择：1=自然目标选择，2=优先取最近目标，3=优先撞人多处 |
| `ai_ChargerChargeHeightDiff` | `"80.0"` | 允许直接冲锋时目标高出自身的最大高度差（小于等于 0 关闭检测） |
