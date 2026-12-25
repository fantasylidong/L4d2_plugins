# [ANNE-AI-27] HardSI Classic 轻量 Jockey 连跳晃点骑乘 AI (`ai_jockey_classic`)

> **定位**：无需 C++ actions 扩展的轻量版 Jockey AI：支持高频跳跃接近、准星规避变向与被推后快速二次起扑。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-27` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_jockey_classic`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | Breezy, High Cookie, Harry, Sorallll, PaimonQwQ, 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-09` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-27-ai_jockey_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-27-ai_jockey_classic.zip) |
| **预编译二进制 (`ai_jockey_new.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_jockey_new.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_jockey_classic/ai_jockey_new.smx) |
| **插件源码 (`ai_jockey_new.sp`)** | 代码审阅或二次开发 | [`ai_jockey_new.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_jockey_classic/ai_jockey_new.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **零原生扩展依赖**：纯 `left4dhooks` 跨平台运行，不依赖任何自定义 GameData（与 `ANNE-AI-09 ai_jockey2` 二选一加载）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-27-ai_jockey_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-27-ai_jockey_classic.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_jockey_new.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_jockey_new`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_JockeyBhopSpeed` | `"80.0"` | Jockey连跳的速度 |
| `ai_JockeyStartHopDistance` | `"800.0"` | Jockey距离生还者多少距离开始主动连跳 |
| `ai_JockeyStumbleRadius` | `"50.0"` | Jockey骑到人后会对多少范围内的生还者产生硬直效果 |
| `ai_JockeyAirAngles` | `"60.0"` | Jockey的速度方向与到目标的向量方向的距离大于这个角度，改变方向 |
