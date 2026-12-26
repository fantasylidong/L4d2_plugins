# [GP-22] HardSI 2.0 轻量特感 AI 总控与突袭连跳核心 (`hardsi_core_2`)

> **定位**：纯 SourcePawn 实现的 HardSI 2.0 轻量特感增强核心（零 C++ actions 扩展依赖），负责全局特感攻击反应加速、爬梯/贴地突袭与基础特感行为增强。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `GP-22` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/hardsi_core_2`） |
| **当前版本** | `2.0` |
| **作者 / 来源** | def075, Caibiii, 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | [`ANNE-AI-01` (`infected_control`)](../../../anne-ai/plugins/infected_control/README.md) · [`GP-21` (`dirspawn`)](../dirspawn/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`GP-22-hardsi_core_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/GP-22-hardsi_core_2.zip) |
| **预编译二进制 (`AI_HardSI_2.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`AI_HardSI_2.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/hardsi_core_2/AI_HardSI_2.smx) |
| **插件源码 (`AI_HardSI_2.sp`)** | 代码审阅或二次开发 | [`AI_HardSI_2.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/hardsi_core_2/AI_HardSI_2.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **纯 SourcePawn 轻量特感 AI 增强核心（`GP-22`）**：**零自定义 C++ `actions` / `anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**若已启用 `ANNE-AI-03..09` Actions 3.0 状态机特感 AI 系列，请勿重复加载本插件**）。

- **零自定义 C++ 扩展门槛**：仅需标准 `SourceMod 1.12` + `left4dhooks` 即可在任何 Linux / Windows 虚拟主机或轻量租用服直接运行，无需安装 `actions` 或 `anne_nextbot` 原生扩展。
- **刷特与个体 AI 解耦搭配**：作为纯 SourcePawn 轻量全局特感增强核心（`GP-22`），可直接搭配 [`ANNE-AI-01` (`infected_control`)](../../../anne-ai/plugins/infected_control/README.md) 或 [`GP-21` (`dirspawn`)](../dirspawn/README.md) 等刷特控制器使用（注意：请勿与 `ANNE-AI-03..09` Actions 3.0 状态机特感 AI 系列同时启用）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`GP-22-hardsi_core_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/GP-22-hardsi_core_2.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `AI_HardSI_2.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load AI_HardSI_2`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_TankSequencePlayBackRate` | `"3.0"` | 坦克攀爬动画加速速率 |
