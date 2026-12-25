# [ANNE-AI-29] 全牛冲锋突变轻量叠加层 (AllCharger Lite) (`all_charger_lite`)

> **定位**：仅 135 行的极简全 Charger 娱乐突变插件：将全部特感配额锁定为高速短 CD（1s 冷却 / 750 冲速）蛮牛冲刺，可叠加在普通模式之上快速开局。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-29` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/all_charger_lite`） |
| **当前版本** | `1.0.1` |
| **作者 / 来源** | 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-30` · `ANNE-AI-04` · `ANNE-AI-22` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-29-all_charger_lite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-29-all_charger_lite.zip) |
| **预编译二进制 (`Allcharger.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`Allcharger.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/all_charger_lite/Allcharger.smx) |
| **插件源码 (`Allcharger.sp`)** | 代码审阅或二次开发 | [`Allcharger.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/all_charger_lite/Allcharger.sp) |
| **公共头文件 (`l4d2tools.inc`)** | 供其他插件编译期调用 Native / Forward | [`l4d2tools.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2tools.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **特色突变刷特模式**（全牛 / 1vHT / 单人多特）：每个独立刷特器单独接管特感生成队列，启用独立刷特器（`ANNE-AI-30..32`）时请勿与常规 `ANNE-AI-01 (infected_control)` 同时加载。

- **极简娱乐突变开关**：与自带 1,150 行完整刷特引擎的 [`ANNE-AI-30 all_charger_spawner`](../all_charger_spawner/README.md) 不同，本轻量版仅锁定兵种配额、强化冲锋极速（`750`）与 `1s` 极短冲锋间隔并定时补刷，无需额外 `anne_si_spawn.txt` GameData。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-29-all_charger_lite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-29-all_charger_lite.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `Allcharger.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load Allcharger`。

## 参数与指令清单（ConVars & Commands）

本插件为即插即用事件/机制型模块，无额外独立自定义 ConVar 或控制台命令（遵循游戏原生导演/模式参数自动生效）。
