# [ANNE-AI-34] 多女巫定时定量生成器 (Multi Witches) (`multi_witches`)

> **定位**：按路线进度与自定义计时器在整张地图生成多只站立/坐姿/游荡 Witch，支撑「女巫派对 (WitchParty)」及高难战役玩法。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-34` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/multi_witches`） |
| **当前版本** | `1.5.4` |
| **作者 / 来源** | Sheleu, Dragokas (AnneHappy 适配优化) · 社区二改 / Anne 深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-33` · `ANNE-AI-35` · `ANNE-SRV-14` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-34-multi_witches.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-34-multi_witches.zip) |
| **预编译二进制 (`l4d_multi_witches.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_multi_witches.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/multi_witches/l4d_multi_witches.smx) |
| **插件源码 (`l4d_multi_witches.sp`)** | 代码审阅或二次开发 | [`l4d_multi_witches.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/multi_witches/l4d_multi_witches.sp) |
| **配套翻译文件 (`l4d_multi_witches.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`l4d_multi_witches.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d_multi_witches.phrases.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Witch 生成与追击增强模块**：各插件职责正交（倒地刷妹 / 定时多妹 / 多人持续追击），可按需单装或组合启用。

- **可控上限与游荡/坐姿比例**：支持控制全图同时存活最大 Witch 数量、刷新周期与惊吓规则，搭配 `ANNE-AI-35 (witch_pursuit_manager)` 与 `ANNE-SRV-14 (anne_witch_kill_heal)` 效果极佳。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-34-multi_witches.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-34-multi_witches.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d_multi_witches.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d_multi_witches`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `l4d_witches_limit` | `"20"` | Sets the limit for witches spawned. If 0, the plugin will not check count witches |
| `l4d_witches_limit_alive` | `"3"` | Sets the limit alive witches. If 0, the plugin will not check count alive witches |
| `l4d_witches_spawn_time_min` | `"20.0"` | Sets the min spawn time for witches spawned by the plugin in seconds |
| `l4d_witches_spawn_time_max` | `"35.0"` | Sets the max spawn time for witches spawned by the plugin in seconds |
| `l4d_witches_distance` | `"1600.0"` | The range from survivors that witch should be removed. If 0, the plugin will not remove witches |
| `l4d_witches_director_witch` | `"1"` | If 1, enable director's witch. If 0, disable director's witch |
