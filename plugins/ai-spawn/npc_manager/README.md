# [ANNE-AI-15] NextBot 分兵种刷新率调度控制器 (`npc_manager`)

> **定位**：按普通感染者、各兵种特感、Witch、Tank 与生还者 Bot 精细调节 NextBot AI 思考 tick 间隔；已深度对接 anne_nextbot C++ 原生调度器消除 DHooks 虚拟机开销。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-15` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/npc_manager`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | 洛琪, 小燐RM, AnneHappy (anne_nextbot 协同版) · 社区二改 / Anne 深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dhooks` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1，强烈推荐：将每帧每实体 ShouldUpdate 调度完全下沉至 C++，零 SP 回调开销)` |
| **关联模块** | `ANNE-EXT-02` · `ANNE-AI-01` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-15-npc_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-15-npc_manager.zip) |
| **预编译二进制 (`l4d2_npc_manager.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_npc_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/npc_manager/l4d2_npc_manager.smx) |
| **插件源码 (`l4d2_npc_manager.sp`)** | 代码审阅或二次开发 | [`l4d2_npc_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/npc_manager/l4d2_npc_manager.sp) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 有向路网刷特与全局协同层**，可同时驱动 Anne 3.0 状态机 AI（`ANNE-AI-03..09`）或 HardSI 2.0/Classic 轻量 AI（`ANNE-AI-19..28`）。

- **与 `ANNE-EXT-02 (anne_nextbot)` 原生联动**：检测到 `anne_nextbot` 加载时，本插件作为纯配置前端通过 `AnneNextBot_Configure` 将 11 个分兵种刷新间隔 ConVar 下发至 C++ 扩展执行，自身不挂任何高频 DHooks 钩子。
- **无扩展自动生成双端 GameData 回退**：未安装 `anne_nextbot` 时，插件启动会自动在 `addons/sourcemod/gamedata/l4d2_npc_manager.txt` 生成内置的 Linux/Windows 双端签名并回退至 DHooks 模式，100-tick 多特高负载服降 CPU 必备。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-15-npc_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-15-npc_manager.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d2_npc_manager.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d2_npc_manager`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `nb_uf_onoff` | `"1"` | 插件是否接管update frequency,1接管,0不接管 |
| `nb_uf_Common` | `"0.02"` | Common的update frequency更新频率. |
| `nb_uf_Smoker` | `"0.05"` | Smoker的update frequency更新频率. |
| `nb_uf_Boomer` | `"0.05"` | Boomer的update frequency更新频率. |
| `nb_uf_Hunter` | `"0.02"` | Hunter的update frequency更新频率. |
| `nb_uf_Spitter` | `"0.05"` | Spitter的update frequency更新频率. |
| `nb_uf_Jockey` | `"0.05"` | Jockey的update frequency更新频率. |
| `nb_uf_Charger` | `"0.05"` | Charger的update frequency更新频率. |
| `nb_uf_Witch` | `"0.02"` | Witch的update frequency更新频率. |
| `nb_uf_Tank` | `"0.02"` | Tank的update frequency更新频率. |
| `nb_uf_sb` | `"0.1"` | Survivor Bot的update frequency更新频率. |
