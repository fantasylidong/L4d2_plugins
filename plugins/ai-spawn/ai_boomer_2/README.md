# [ANNE-AI-23] HardSI 2.0 轻量 Boomer 连跳与扫掠喷吐 AI (`ai_boomer_2`)

> **定位**：无需 C++ actions 扩展的第二代轻量 Boomer AI：支持连跳切入、高抛仰角喷吐与喷吐期视角甩动覆盖多目标。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-23` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_boomer_2`） |
| **当前版本** | `2.0` |
| **作者 / 来源** | 夜羽真白 · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-05` · `ANNE-AI-19` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-23-ai_boomer_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-23-ai_boomer_2.zip) |
| **预编译二进制 (`ai_boomer_2.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_boomer_2.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_boomer_2/ai_boomer_2.smx) |
| **插件源码 (`ai_boomer_2.sp`)** | 代码审阅或二次开发 | [`ai_boomer_2.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_boomer_2/ai_boomer_2.sp) |
| **公共头文件 (`treeutil.inc`)** | 供其他插件编译期调用 Native / Forward | [`treeutil.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/treeutil.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **零原生扩展依赖**：仅依赖 `left4dhooks`，开箱即用强化 AI Boomer 走位连跳与喷吐角度（与 `ANNE-AI-05 ai_boomer3` 二选一加载）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-23-ai_boomer_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-23-ai_boomer_2.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_boomer_2.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_boomer_2`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_BoomerBhop` | `"1"` | 是否开启 Boomer 连跳 |
| `ai_BoomerBhopSpeed` | `"150.0"` | Boomer 连跳速度 |
| `ai_BoomerJumpVomit` | `"0"` | 是否允许 Boomer 已在空中时主动喷吐；不额外强制起跳，原连跳逻辑照常 |
| `ai_BoomerUpVision` | `"1"` | Boomer 喷吐时是否上抬视角 |
| `ai_BoomerTurnVision` | `"1"` | Boomer 喷吐时是否旋转视角 |
| `ai_BoomerForceBile` | `"0"` | 是否开启生还者到 Boomer 喷吐范围内强制被喷 |
| `ai_BoomerBileFindRange` | `"300"` | 在这个距离内有被控或倒地的生还 Boomer 会优先攻击，0 = 禁用 |
| `ai_BoomerTurnInterval` | `"15"` | Boomer 喷吐旋转视角时每隔多少帧转移一个目标 |
| `ai_BoomerDegreeForceBile` | `"10"` | 是否允许目标和 Boomer 视角处在这个角度内且能看到目标头部强制喷吐，0 = 禁用 |
| `ai_BoomerAutoFrame` | `"1"` | 是否允许 Boomer 根据目标的角度自动计算视野在下一个目标的帧数 |
