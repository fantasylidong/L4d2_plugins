# [ANNE-GP-06] 被控起身硬直时长自定义控制 (`getup_time_control`)

> 一句话定位：自由调节生还者被 Hunter 飞扑或被 Charger 撞飞/撞墙/砸地解控后的起身动画硬直秒数，并修复双倍起身 Bug。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-06` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/getup_time_control`） |
| **当前版本** | `1.7.4` |
| **作者 / 来源** | Blade, ProdigySim, Die Teetasse, Stabby, Jahze, A1m`, 东 · 旧仓独有二改定制版（在经典起身修复基础上扩展四类起身秒数倍率控制） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-23` 起身与友伤无敌帧控制](../godframes_control/README.md) · [`ANNE-GP-29` 1vAI 秒起身训练辅助](../1vai_training/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-06-getup_time_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-06-getup_time_control.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_gettimecontrol.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/getup_time_control/l4d2_gettimecontrol.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_gettimecontrol.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/getup_time_control/l4d2_gettimecontrol.sp) |

## 核心功能与解耦设计说明

- **精确到动作类型的起身秒数调节**：通过实时计算动画帧率缩放 `m_flPlaybackRate`，将 Hunter 扑倒起身以及 Charger 普通撞飞、撞墙起身、长时间砸地起身分别精确锁定至指定秒数。
- **兼容修复经典起身异常**：内置 Tank 拳击/石头打断起身修复与起身动画堆叠防护，适合高特速攻服缩短起身硬直或娱乐服调节节奏。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-06-getup_time_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-06-getup_time_control.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_gettimecontrol.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/getup_time_control/l4d2_gettimecontrol.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_gettimecontrol` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `hunterpouncegetptime` | `2.2` | 被 Hunter 扑倒解救后的起身硬直时长（秒） |
| `chargerstandardgetuptime` | `2.9` | 被 Charger 普通冲撞后的标准起身时长（秒） |
| `chargerslammedwallgetuptime` | `3.9` | 被 Charger 携带撞墙解控后的起身时长（秒） |
| `chargerslammedgroundgetuptime` | `4.0` | 被 Charger 按地锤击解控后的起身时长（秒） |
| `longer_tank_punch_getup` | `0` | 被 Tank 拳击击飞后是否使用加长版起身动画（`0`=标准快速起身，`1`=长起身） |
| `rock_punch_fix` | `1` | 是否修复起身期间再次吃 Tank 拳/石导致的起身硬直异常 |
