# [ANNE-GP-08] Tank 投石延迟补偿与自定义球体判定 (`rock_lagcomp`)

> 一句话定位：为生还者点射打碎 Tank 石头提供高精度回溯延迟补偿、脱手保护无敌帧与按枪械距离分档的伤害结算。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-08` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/rock_lagcomp`） |
| **当前版本** | `2.3.0-anne` |
| **作者 / 来源** | Luckylockm, Harry, Silvers, AnneHappy · AnneHappy 深度重构版（脱手检测无敌帧 + 枪械属性联动 + 零额外私有 gamedata） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-09` AI Tank 智能投石修正](../smart_ai_rock/README.md) · [`ANNE-GP-11` 枪械属性修改器](../weapon_attributes/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-08-rock_lagcomp.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-08-rock_lagcomp.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_rock_lagcomp.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/rock_lagcomp/l4d_rock_lagcomp.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d_rock_lagcomp.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/rock_lagcomp/l4d_rock_lagcomp.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`l4d_rock_lagcomp.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d_rock_lagcomp.phrases.txt) |

## 核心功能与解耦设计说明

- **高 Ping 公平打石体验**：记录 Tank 石头飞行历史轨迹快照，按开火玩家的真实网络延迟与插值（Lerp）回溯命中判定，解决高延迟玩家准星套中石头却打空气的痛点。
- **精确脱手无敌帧（`sm_rock_release_godframes`）**：结合 Tank 投石动作实际脱手时刻计算保护期（默认脱手后 `0.15s` 可打碎），避免在石头尚在 Tank 手中/头顶举起阶段就被贴脸秒碎，同时支持保护期内半透明/染色视觉提示。
- **自适应武器伤害与射程边界**：支持设定全局最小/最大打石有效距离及自定义球形 Hitbox 半径。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-08-rock_lagcomp.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-08-rock_lagcomp.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d_rock_lagcomp.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/rock_lagcomp/l4d_rock_lagcomp.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d_rock_lagcomp` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `sm_rock_lagcomp` | `1` | 是否开启射线枪械射击 Tank 石头的延迟补偿（`1`=开启，`0`=关闭） |
| `sm_rock_hitbox` | `1` | 是否启用自定义石头球形碰撞体积与伤害接管 |
| `sm_rock_hitbox_radius` | `30` | 自定义石头球形受击判定半径 |
| `sm_rock_godframes` | `1.7` | 未检测到脱手事件时的兜底生成保护时长（秒） |
| `sm_rock_release_godframes` | `0.15` | 石头实际脱离 Tank 手部后的短暂保护无敌秒数（`0`=脱手即刻可打） |
| `sm_rock_godframes_render` | `1` | 石头处于无敌保护帧期间是否显示视觉染色反馈 |
| `sm_rock_range_min_all` | `1` | 允许对石头造成伤害的最小射击距离 |
| `sm_rock_range_max_all` | `2000` | 允许对石头造成伤害的最大射击距离（`0`=不限制） |
| `sm_rock_print` | `0` | 是否在聊天/控制台输出每次打石的伤害与距离调试信息 |
