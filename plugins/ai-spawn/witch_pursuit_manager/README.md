# [ANNE-AI-35] 多人生还者 Witch 持续追击与仇恨接管管理器 (`witch_pursuit_manager`)

> **定位**：基于 Actions 状态机与专用 GameData 强化多人服 Witch 惊吓追击行为：修复 5+ 生还者换人/倒地后 Witch 丢失目标发呆退走的问题，支持连环追杀。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-35` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/witch_pursuit_manager`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | Easy, 小燐RM, DeepSeek (CompetitiveWithAnne 稳定性修复) · 社区二改 / Anne 深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-EXT-04` · `ANNE-AI-33` · `ANNE-AI-34` · `ANNE-FIX-17` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-35-witch_pursuit_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-35-witch_pursuit_manager.zip) |
| **预编译二进制 (`l4d2_witch_pursuit_manager.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_witch_pursuit_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/witch_pursuit_manager/l4d2_witch_pursuit_manager.smx) |
| **插件源码 (`l4d2_witch_pursuit_manager.sp`)** | 代码审阅或二次开发 | [`l4d2_witch_pursuit_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/witch_pursuit_manager/l4d2_witch_pursuit_manager.sp) |
| **配套 GameData (`l4d2_witch_pursuit_manager.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_witch_pursuit_manager.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_witch_pursuit_manager.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Witch 生成与追击增强模块**：各插件职责正交（倒地刷妹 / 定时多妹 / 多人持续追击），可按需单装或组合启用。

- **解决 4+ 多人服 Witch 仇恨断链顽疾**：在多人生还者或中途闲置/换角场景下精准维护 Witch 追击目标交接，并支持处决首名倒地目标后按配置继续追击周围生还者。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-35-witch_pursuit_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-35-witch_pursuit_manager.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d2_witch_pursuit_manager.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d2_witch_pursuit_manager`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `l4d2_witch_pursuit_manager_enable` | `"1"` | === Plugin master switch (0: off \| 1: on) === |
| `l4d2_witch_pursuit_manager_debug` | `"0"` | === Debug output (0: off \| 1: on) === |
| `l4d2_witch_pursuit_manager_safezone` | `"0"` | === Allow the Witch to pursue into safe areas (0: no \| 1: yes) === |
| `l4d2_witch_pursuit_manager_switch_survivor` | `"1"` | === Whether the Witch may transfer her target to another survivor (0: no \| 1: yes) === |
| `l4d2_witch_pursuit_manager_switch_infected` | `"0"` | === Whether the Witch may transfer her target to an infected (0: no \| 1: yes) === |
