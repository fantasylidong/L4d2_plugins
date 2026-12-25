# [ANNE-GP-04] Tank 拳击/投石/打铁战绩统计播报（适配让克） (`tank_facts_announce`)

> 一句话定位：统计并播报每只 Tank 存活期间的拳击、石头命中、打铁、击倒/击杀人数与总伤害，原生兼容 tankswap 让克不断统计。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-04` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/tank_facts_announce`） |
| **当前版本** | `1.7` |
| **作者 / 来源** | Forgetest, Griffin, Blade, 东 (tankswap 适配) · 抢救自旧仓 `未分类/` 定制适配版（软依赖 `tankswap`） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-03` Tank 让克面板](../tankswap/README.md)（可选软联动） · [`ANNE-GP-01` 生还者对 Tank 伤害统计](../tank_damage_announce/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-04-tank_facts_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-04-tank_facts_announce.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_tank_facts_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_facts_announce/l4d2_tank_facts_announce.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_tank_facts_announce.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_facts_announce/l4d2_tank_facts_announce.sp) |
| **内置翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/l4d2_tank_facts_announce.phrases.txt`（未放时插件内置中文自动兜底） | [`l4d2_tank_facts_announce.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_facts_announce/translations/l4d2_tank_facts_announce.phrases.txt) |

## 核心功能与解耦设计说明

- **与 `ANNE-GP-01` 视角互补**：`ANNE-GP-01` 统计**生还者打了 Tank 多少血**，而本插件统计 **Tank 对生还者打中了几拳、几块石头、几次铁以及总输出**，两者搭配即可呈现完整的克局攻防复盘。
- **原生软联动 `ANNE-GP-03` (`tankswap`)**：通过 `#undef REQUIRE_PLUGIN` 可选监听 `OnIsTankPass(int target)`，当发生让克或管理员接管时自动无缝切换当前 Tank 控制者引用，不会在让克替换瞬间误提前触发死亡战绩播报；未安装 `tankswap` 时同样可独立运行。
- **内置中文兜底与三语种翻译包**：随完整包附带中/英/繁 `l4d2_tank_facts_announce.phrases.txt`，且单文件部署 `.smx` 时自动回退内置中文格式。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-04-tank_facts_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-04-tank_facts_announce.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_tank_facts_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_facts_announce/l4d2_tank_facts_announce.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_tank_facts_announce` 即可生效。

## 核心参数与指令（ConVars & Commands）

> 本插件开箱即用，无需配置额外 ConVar 或控制台指令（按地图事件与游戏状态自动生效）。
