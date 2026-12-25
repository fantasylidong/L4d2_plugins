# [ANNE-GP-09] AI Tank 投石动作与准星粘滞修正 (`smart_ai_rock`)

> 一句话定位：禁用 AI Tank 诡异的低手抛石动作，并修复投石出手后视角准星锁定残留导致的轨迹突变问题。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-09` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/smart_ai_rock`） |
| **当前版本** | `2.2` |
| **作者 / 来源** | Forgetest, CanadaRox, AnneHappy · Anne 性能优化二改版（动态按需挂载生还者/Tank 钩子，无克时零开销） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-08` Tank 投石延迟补偿](../rock_lagcomp/README.md) · [`ANNE-AI-03` Tank 3.0 战术状态机](../../ai-spawn/ai_tank3/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-09-smart_ai_rock.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-09-smart_ai_rock.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`smart_ai_rock.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/smart_ai_rock/smart_ai_rock.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`smart_ai_rock.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/smart_ai_rock/smart_ai_rock.sp) |

## 核心功能与解耦设计说明

- **拦截低手抛石（Underhand Throw）**：统一规范 AI Tank 的投石起手动作，消除低手近抛穿模或难以预判的反直觉出手。
- **修复出手后准星粘滞**：修正原版 AI Tank 在投石释放瞬间后仍短暂锁死朝向的问题，使 AI Tank 投石衔接追击更自然。
- **热路径性能优化**：经过 Anne 外围插件级联止血优化，仅在场上实际存在 AI Tank 时激活相关监听。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-09-smart_ai_rock.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-09-smart_ai_rock.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`smart_ai_rock.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/smart_ai_rock/smart_ai_rock.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load smart_ai_rock` 即可生效。

## 核心参数与指令（ConVars & Commands）

> 本插件开箱即用，无需配置额外 ConVar 或控制台指令（按地图事件与游戏状态自动生效）。
