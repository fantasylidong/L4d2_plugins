# [ANNE-AI-10] 特感目标选择覆盖与有向路网仇恨分配 (`l4d_target_override`)

> **定位**：基于银色原版深度重构的 3.3 特感选靶引擎：支持按兵种配置目标优先级，并接入 anne_spawn_accel 真实有向 Nav 路网距离场替代隔墙直线距离选敌。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-10` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/l4d_target_override`） |
| **当前版本** | `3.3` |
| **作者 / 来源** | SilverShot, morzlee · 社区二改与深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-01 (anne_spawn_accel >= 1.7.2，启用 O(1) 反向路网距离场选敌，缺失时自动回退直线距离)` |
| **关联模块** | `ANNE-EXT-01` · `ANNE-AI-01` · `ANNE-AI-11` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-10-l4d_target_override.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-10-l4d_target_override.zip) |
| **预编译二进制 (`l4d_target_override.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_target_override.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/l4d_target_override/l4d_target_override.smx) |
| **插件源码 (`l4d_target_override.sp`)** | 代码审阅或二次开发 | [`l4d_target_override.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/l4d_target_override/l4d_target_override.sp) |
| **配套 GameData (`l4d_target_override.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d_target_override.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d_target_override.txt) |
| **公共头文件 (`l4d_target_override.inc`)** | 供其他插件编译期调用 Native / Forward | [`l4d_target_override.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d_target_override.inc) |
| **默认配置文件 (`l4d_target_override.cfg`)** | 放入 `left4dead2/addons/sourcemod/data/l4d_target_override.cfg` | [`l4d_target_override.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/l4d_target_override/l4d_target_override.cfg) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **真实有向路网距离选敌**：传统特感选靶按欧氏直线距离判断“最近生还者”，常在上下楼或隔墙地形出现特感对着一墙之隔却需绕远路的目标死磕；接入 `ANNE-EXT-01 (anne_spawn_accel)` 的 0.2s 反向距离场后，可 O(1) 选出真实步行路网最近目标。
- **开箱即用默认规则配置**：随包附带 `l4d_target_override.cfg`（解压至 `addons/sourcemod/data/l4d_target_override.cfg`），支持按特感种类精细定制倒地、挂边、被控、黑白及落单目标权重。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-10-l4d_target_override.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-10-l4d_target_override.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d_target_override.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d_target_override`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_to_reload` | *(管理员命令)* | Reloads the data config. |
| `sm_to_status` | *(管理员命令)* | Shows the targeting ledger and caps. |
| `l4d_target_override_nav_field` | `"1"` | Use anne_spawn_accel O(1) reverse nav distance field for survivor target distance (0=Euclidean fallback). |
