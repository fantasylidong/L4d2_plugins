# [ANNE-AI-24] HardSI 2.0 轻量 Spitter 被控优先集火与连跳 AI (`ai_spitter_2`)

> **定位**：无需 C++ actions 扩展的第二代轻量 Spitter AI：支持自定义被控目标特感优先级（ai_SpitterPinnedPr）与连跳走位。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-24` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_spitter_2`） |
| **当前版本** | `2.0` |
| **作者 / 来源** | 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-06` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-24-ai_spitter_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-24-ai_spitter_2.zip) |
| **预编译二进制 (`ai_spitter_2.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_spitter_2.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_spitter_2/ai_spitter_2.smx) |
| **插件源码 (`ai_spitter_2.sp`)** | 代码审阅或二次开发 | [`ai_spitter_2.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_spitter_2/ai_spitter_2.sp) |
| **公共头文件 (`treeutil.inc`)** | 供其他插件编译期调用 Native / Forward | [`treeutil.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/treeutil.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **可配置被控集火优先级**：通过 `ai_SpitterPinnedPr`（如 `6,3,1,5` 按牛/猎/烟/猴顺序）优先往被控生还者脚下吐酸液，无额外 GameData 或自定义 C++ 扩展要求（与 `ANNE-AI-06 ai_spitter3` 二选一加载）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-24-ai_spitter_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-24-ai_spitter_2.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_spitter_2.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_spitter_2`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_SpitterBhop` | `"1"` | 是否开启 Spitter 连跳功能 |
| `ai_SpitterBhopSpeed` | `"100"` | Spitter 连跳的速度 |
| `ai_SpitterTarget` | `"3"` | Spitter 目标选择：1=默认 2=最近 3=被控优先，否则第一个生还 4=人多处 |
| `ai_SpitterPinnedPr` | `"6,3,1,5"` | 被控目标优先级（被控特感编号，逗号分隔） |
| `ai_SpiiterDieAfterSpit` | `"0"` | 是否开启 Spitter 吐完痰后处死功能 |
