# [ANNE-AI-02] Actions 3.0 特感跨兵种战术协同黑板 (`anne_ai_blackboard`)

> **定位**：为 Actions 3.0 各兵种特感 AI 提供跨插件集火目标广播、控人意图预约、危险火区与胆汁状态共享的战术黑板中心。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-02` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/anne_ai_blackboard`） |
| **当前版本** | `1.0.2` |
| **作者 / 来源** | morzlee · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-01 (anne_spawn_accel)` |
| **关联模块** | `ANNE-AI-01` · `ANNE-AI-03` · `ANNE-AI-04` · `ANNE-AI-05` · `ANNE-AI-06` · `ANNE-AI-07` · `ANNE-AI-08` · `ANNE-AI-09` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-02-anne_ai_blackboard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-02-anne_ai_blackboard.zip) |
| **预编译二进制 (`anne_ai_blackboard.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_ai_blackboard.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/anne_ai_blackboard/anne_ai_blackboard.smx) |
| **插件源码 (`anne_ai_blackboard.sp`)** | 代码审阅或二次开发 | [`anne_ai_blackboard.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/anne_ai_blackboard/anne_ai_blackboard.sp) |
| **配套 GameData (`anne_ai_blackboard.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`anne_ai_blackboard.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_ai_blackboard.txt) |
| **公共头文件 (`anne_ai_blackboard.inc`)** | 供其他插件编译期调用 Native / Forward | [`anne_ai_blackboard.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_ai_blackboard.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Actions 3.0 NextBot 状态机特感 AI 系列（`ANNE-AI-02..09`）**，需搭配 [`EXT-06` (`actions`)](../../../extensions/actions/README.md) 并推荐同装 [`ANNE-EXT-02` (`anne_nextbot`)](../../extensions/anne_nextbot/README.md)；若服务器不便安装自定义 C++ `actions` 扩展，可改用纯 SourcePawn 轻量总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)（**切勿将 3.0 状态机系列与 `GP-22` 同时加载**）。

- **跨兵种协同态势共享**：通过 `anne_ai_blackboard` 插件库向 Tank、Charger、Boomer、Spitter、Smoker、Hunter、Jockey 暴露统一的战术黑板 Native，共享当前被胆汁覆盖目标、被控生还者、地面燃烧瓶/火区坐标与冲锋集火窗口。
- **100% 软依赖可选设计**：所有 Actions 3.0 单兵种 AI 插件均以 `#undef REQUIRE_PLUGIN` / `MarkNativeAsOptional` 方式接入本黑板——加载本插件即激活多特战术联动，不加载时各兵种 AI 亦可完全独立运行。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-02-anne_ai_blackboard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-02-anne_ai_blackboard.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `anne_ai_blackboard.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load anne_ai_blackboard`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_anne_blackboard_status` | *(管理员命令)* | Shows AI Tactical Blackboard state and SDKCall readiness. |
| `anne_ai_coop_signal` | `"1"` | Enable cross-SI cooperative attack signal tracking (0=off, 1=on). |
