# [ANNE-GP-03] Tank 让克面板与 AI 代打接管 (`tankswap`)

> 一句话定位：对抗与内鬼模式 Tank 让克菜单插件，支持指定让克、随机甩锅、移交加强 AI 代打与管理员接管，并提供 OnIsTankPass 全局联动通知。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-03` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/tankswap`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | AtomicStryker, 东 (fantasylidong) · 抢救自旧仓 `未分类/` 并升级至 SM 1.12 新语法与 `left4dhooks` 原生 SDK 接口 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-04` Tank 攻击战绩播报](../tank_facts_announce/README.md) · [`ANNE-GP-05` 受伤/涉水减速控制](../slowdown_control/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-03-tankswap.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-03-tankswap.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_tankswap.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tankswap/l4d2_tankswap.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_tankswap.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tankswap/l4d2_tankswap.sp) |
| **内置翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/l4d2_tankswap.phrases.txt`（未放时插件内置中文自动兜底） | [`l4d2_tankswap.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tankswap/translations/l4d2_tankswap.phrases.txt) |
| **公共开发头文件 (`.inc` Raw)** | 供联动插件调用 Native / Forward | [`tankswap.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/tankswap.inc) |

## 核心功能与解耦设计说明

- **告别过时 `l4d2addresses.txt` 签名依赖**：全面迁移至 `left4dhooks` 原生 `L4D_ReplaceTank` 与 `L4D_ReplaceWithBot` 接口，在 TLS 最新版 Linux/Windows 双端稳定运行。
- **支持指定让克、随机让克与移交加强 AI 代打**：除常规让给特感队友外，保留作者定制的「交给加强 AI Tank 代打」选项与管理员 `!taketank` 一键接管指令。
- **完整 `OnIsTankPass(int target)` 跨插件联动契约**：严格匹配 `include/tankswap.inc` 转发新控克玩家索引（AI 代打传 `0`），防止让克瞬间误触发 `ANNE-GP-04` 死亡结算或 `ANNE-GP-05` 重复刷屏；内置中英繁翻译兜底，即使单下 `.smx` 也不会因缺翻译报错退载。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-03-tankswap.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-03-tankswap.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_tankswap.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tankswap/l4d2_tankswap.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_tankswap` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_tankswap_timelimit` | `10` | 主控 Tank 玩家可呼出/操作让克菜单的限时秒数 |
| `l4d2_tankswap_choicetype` | `2` | 让克触发方式：`0`=禁用，`1`=按 `R` 键呼出菜单，`2`=生成 Tank 后自动弹出面板 |
| `sm_taketank` | `(管理员指令)` | 特感阵营管理员（`ADMFLAG_CHEATS`）立即接管当前场上真人 Tank |
