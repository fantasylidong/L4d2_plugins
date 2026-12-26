# [ANNE-AI-13] 特感生成出击助推与起步加速 (`si_push_when_spawn`)

> **定位**：在特感刚刷出或跨高台切入时沿路径前瞻方向赋予受控初速度助推，缩短刷出后发呆起步窗口，强化多特同步压迫感。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-13` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/si_push_when_spawn`） |
| **当前版本** | `1.1.0.1` |
| **作者 / 来源** | 夜羽真白, morzlee · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1)` |
| **关联模块** | `ANNE-AI-01` · `ANNE-AI-14` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-13-si_push_when_spawn.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-13-si_push_when_spawn.zip) |
| **预编译二进制 (`si_push_when_spawn.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`si_push_when_spawn.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/si_push_when_spawn/si_push_when_spawn.smx) |
| **插件源码 (`si_push_when_spawn.sp`)** | 代码审阅或二次开发 | [`si_push_when_spawn.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/si_push_when_spawn/si_push_when_spawn.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **刷出即同步突进**：结合路径前瞻方向与落点安全检测，为刚刷出的 AI 特感提供自然的起步冲量，消除高台屋顶刷出后慢吞吞走到边缘的时间差。
- **完全独立可选**：不绑定特定刷特器，无论配合 `ANNE-AI-01 (infected_control)` 还是导演刷特 `GP-21 (dirspawn)` 均可即插即用。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-13-si_push_when_spawn.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-13-si_push_when_spawn.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `si_push_when_spawn.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load si_push_when_spawn`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `l4d2_si_push_enable` | `"1"` | 是否开启特感刷出时向着生还方向推动效果 |
| `l4d2_si_push_infected` | `"2,4,5,6"` | 哪些种类的特感允许刷出时推动 |
| `l4d2_si_push_allow_player` | `"0"` | 是否允许玩家特感刷出时进行推动 |
| `l4d2_si_push_force` | `"600"` | 特感刷出时的推动力度 |
| `l4d2_si_push_only_high` | `"0"` | 是否开启只有在高处刷出的特感才允许推动 |
| `l4d2_si_push_height` | `"200"` | 特感在高于目标生还者这么高的地方刷出被认为是高处 |
