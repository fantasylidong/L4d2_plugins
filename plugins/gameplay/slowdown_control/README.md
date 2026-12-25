# [ANNE-GP-05] 枪械受击与涉水减速精细控制（适配让克） (`slowdown_control`)

> 一句话定位：精细接管生还者与特感/Tank 的涉水移速、单发枪械命中减速权重及下蹲移速，兼容 tankswap 让克防重复刷屏。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-05` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/slowdown_control`） |
| **当前版本** | `2.7.2` |
| **作者 / 来源** | Visor, Sir, darkid, Forgetest, A1m`, Derpduck, 东 · 旧仓 `2.7.2` 定制增强版（修复 `OnIsTankPass` 原型并软依赖 `tankswap`） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-03` Tank 让克面板](../tankswap/README.md)（可选软联动） · [`ANNE-GP-11` 枪械属性修改器](../weapon_attributes/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-05-slowdown_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-05-slowdown_control.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_slowdown_control.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/slowdown_control/l4d2_slowdown_control.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_slowdown_control.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/slowdown_control/l4d2_slowdown_control.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`l4d2_slowdown_control.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_slowdown_control.phrases.txt) |

## 核心功能与解耦设计说明

- **分枪械独立受击减速权重**：支持按手枪、马格南、Uzi、消音 SMG、M16、AK47、SCAR、单发霰弹、连发霰弹、猎枪、鸟狙、连狙独立配置命中特感/Tank 时的减速系数。
- **克局涉水移速动态切换**：可分别设定平时生还者涉水速度、克局期间生还者涉水速度与 Tank 涉水移速，并在克登场/死亡时自动播报提示。
- **`tankswap` 可选软联动防刷屏**：通过 `#undef REQUIRE_PLUGIN` 可选接入 `OnIsTankPass(int target)`，让克移交控制权时抑制多余的涉水减速提示；未装 `tankswap` 时零依赖独立运行。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-05-slowdown_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-05-slowdown_control.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_slowdown_control.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/slowdown_control/l4d2_slowdown_control.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_slowdown_control` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_slowdown_gunfire_si` | `0.0` | 特感被枪械命中的最大减速比例（`-1`=原版，`0.0`=无减速，`0.01~1.0`=1%~100%） |
| `l4d2_slowdown_gunfire_tank` | `0.2` | Tank 被枪械命中的最大减速比例 |
| `l4d2_slowdown_water_tank` | `-1` | Tank 涉水最大移速（`-1`=不接管，`0`=原版，`210`=正常奔跑速度） |
| `l4d2_slowdown_water_survivors` | `-1` | 非克局期间生还者涉水最大移速（`-1`=不接管，`220`=正常满速） |
| `l4d2_slowdown_water_survivors_during_tank` | `0` | 克局期间生还者涉水最大移速（`0`=不接管，`220`=无涉水惩罚） |
| `l4d2_slowdown_limpspeed` | `220` | 生还者黄血/红血跛行移速上限 |
| `l4d2_slowdown_tank_speed_vs` | `210` | 对抗模式下 Tank 基础移动速度 |
| `l4d2_slowdown_crouch_speed_mod` | `1.0` | 指定触发区域内下蹲移速倍率修正 |
