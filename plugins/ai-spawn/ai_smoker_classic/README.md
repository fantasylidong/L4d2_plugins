# [ANNE-AI-25] HardSI Classic 轻量 Smoker 连跳与秒拉增强 AI (`ai_smoker_classic`)

> **定位**：无需 C++ actions 扩展的轻量版 Smoker AI：支持连跳接近、视野内快速出舌及受伤/被瞄规避。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-25` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_smoker_classic`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | Breezy, High Cookie, Harry, Sorallll, PaimonQwQ, 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-07` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-25-ai_smoker_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-25-ai_smoker_classic.zip) |
| **预编译二进制 (`ai_smoker_new.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_smoker_new.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_smoker_classic/ai_smoker_new.smx) |
| **插件源码 (`ai_smoker_new.sp`)** | 代码审阅或二次开发 | [`ai_smoker_new.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_smoker_classic/ai_smoker_new.sp) |
| **公共头文件 (`ai_smoker_new.inc`)** | 供其他插件编译期调用 Native / Forward | [`ai_smoker_new.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/ai_smoker_new.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **轻量跨平台 Smoker 强化**：纯 SourcePawn + `left4dhooks` 实现，无需安装 `actions` 扩展与额外签名文件（与 `ANNE-AI-07 ai_smoker3` 二选一加载）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-25-ai_smoker_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-25-ai_smoker_classic.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_smoker_new.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_smoker_new`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_SmokerBhop` | `"1"` | 是否开启Smoker连跳 |
| `ai_SmokerBhopSpeed` | `"90.0"` | Smoker连跳的速度 |
| `ai_SmokerTarget` | `"1"` | Smoker优先选择的目标：1=距离最近，2=手持喷子的人（无则最近），3=落单者或超前者（无则最近），4=正在换弹的人（无则最近） |
| `ai_SmokerMeleeAvoid` | `"0"` | Smoker的目标如果手持近战则切换目标 |
| `ai_SmokerLeftBehindDistance` | `"7.0"` | 玩家距离团队多远判定为落后或超前 |
| `ai_SmokerDistantPercent` | `"0.80"` | 舌头如果处在这个系数 * 舌头长度的距离范围内，则会立刻拉人 |
