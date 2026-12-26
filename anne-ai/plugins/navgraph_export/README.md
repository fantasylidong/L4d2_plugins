# [ANNE-AI-16] 有向 Nav 路网离线导出与诊断工具 (`navgraph_export`)

> **定位**：配合 anne_spawn_accel 导出当前地图有向 Nav 拓扑图、进度距离与坏 Flow 诊断信息，供三方图刷特路网验收与离线分析使用。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-16` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/navgraph_export`） |
| **当前版本** | `1.2` |
| **作者 / 来源** | morzlee, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-01 (anne_spawn_accel >= 1.7.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-EXT-01` · `ANNE-AI-01` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-16-navgraph_export.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-16-navgraph_export.zip) |
| **预编译二进制 (`anne_navgraph_export.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_navgraph_export.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/navgraph_export/anne_navgraph_export.smx) |
| **插件源码 (`anne_navgraph_export.sp`)** | 代码审阅或二次开发 | [`anne_navgraph_export.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/navgraph_export/anne_navgraph_export.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **三方图 Nav 质量体检利器**：导出 `addons/sourcemod/data/anne_navgraph/` 路网数据并输出断连区域、动态电梯及 Flow 异常统计；仅在调试或批量预热地图路网时按需加载，日常正式对局无需常驻。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-16-navgraph_export.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-16-navgraph_export.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `anne_navgraph_export.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load anne_navgraph_export`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_navgraph_export` | *(管理员命令)* | 插件注册指令 |
