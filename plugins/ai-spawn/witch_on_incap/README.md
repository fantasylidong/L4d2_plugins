# [ANNE-AI-33] 生还者倒地自动刷新妹子 (Witch on Incap) (`witch_on_incap`)

> **定位**：每当有生还者倒地时自动在附近生成一只 Witch 并全服多语言播报，修复旧版 IncapSpwanWitch 重复生成与硬编码报错缺陷。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-33` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/witch_on_incap`） |
| **当前版本** | `1.1` |
| **作者 / 来源** | epilimic, morzlee (多语言修复版) · 社区二改 / Anne 深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外扩展依赖（仅标准 SourceMod 1.12） |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-34` · `ANNE-AI-35` · `ANNE-SRV-14` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-33-witch_on_incap.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-33-witch_on_incap.zip) |
| **预编译二进制 (`witch_on_incap.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`witch_on_incap.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/witch_on_incap/witch_on_incap.smx) |
| **插件源码 (`witch_on_incap.sp`)** | 代码审阅或二次开发 | [`witch_on_incap.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/witch_on_incap/witch_on_incap.sp) |
| **配套翻译文件 (`witch_on_incap.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`witch_on_incap.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/witch_on_incap.phrases.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Witch 生成与追击增强模块**：各插件职责正交（倒地刷妹 / 定时多妹 / 多人持续追击），可按需单装或组合启用。

- **女巫派对娱乐核心组件**：生还者一旦倒地立即触发连锁 Witch 压力，零外部扩展依赖，已修复旧仓库 `IncapSpwanWitch/` 下多个试验半成品的 Bug，直接配齐多语言翻译开箱即用。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-33-witch_on_incap.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-33-witch_on_incap.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `witch_on_incap.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load witch_on_incap`。

## 参数与指令清单（ConVars & Commands）

本插件为即插即用事件/机制型模块，无额外独立自定义 ConVar 或控制台命令（遵循游戏原生导演/模式参数自动生效）。
