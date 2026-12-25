# [ANNE-AI-26] HardSI Classic 轻量 Hunter 折线飞扑与防空爆 AI (`ai_hunter_classic`)

> **定位**：无需 C++ actions 扩展的经典款高机动 Hunter AI：支持快速爬行起扑、准星注视侧向交叉飞扑与随机高斯偏角防空爆。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-26` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_hunter_classic`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | Breezy, 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-08` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-26-ai_hunter_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-26-ai_hunter_classic.zip) |
| **预编译二进制 (`ai_hunter_new.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_hunter_new.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_hunter_classic/ai_hunter_new.smx) |
| **插件源码 (`ai_hunter_new.sp`)** | 代码审阅或二次开发 | [`ai_hunter_new.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_hunter_classic/ai_hunter_new.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **经典 HardSI 飞扑手感**：代码精炼（492 行）、CPU 开销极低，非常适合纯 1vHT 练习服或未安装 `actions` 扩展的战役多特服（与 `ANNE-AI-08 ai_hunter2` 二选一加载）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-26-ai_hunter_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-26-ai_hunter_classic.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_hunter_new.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_hunter_new`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_fast_pounce_proximity` | `"1000.0"` | At what distance to start pouncing fast |
| `ai_pounce_vertical_angle` | `"7.0"` | Vertical angle to which AI hunter pounces will be restricted |
| `ai_pounce_angle_mean` | `"10.0"` | Mean angle produced by Gaussian RNG |
| `ai_pounce_angle_std` | `"20.0"` | One standard deviation from mean as produced by Gaussian RNG |
| `ai_straight_pounce_proximity` | `"200.0"` | Distance to nearest survivor at which hunter will consider pouncing straight |
| `ai_aim_offset_sensitivity_hunter` | `"180.0"` | If the hunter has a target, it will not straight pounce if the target's aim on the horizontal axis is within this radius |
| `ai_wall_detection_distance` | `"-1.0"` | How far in front of himself infected bot will check for a wall. Use '-1' to disable feature |
