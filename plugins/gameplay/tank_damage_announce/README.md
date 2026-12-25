# [ANNE-GP-01] 多人 Tank 伤害结算与血量同步播报 (`tank_damage_announce`)

> 一句话定位：支持 8 人以上多生还者同场及多克并存的 Tank 伤害百分比、存活时长与团灭残血结算播报插件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-01` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/tank_damage_announce`） |
| **当前版本** | `2023.01.16` |
| **作者 / 来源** | 夜羽真白 (AnneHappy 适配) · Anne 生态定制增强（补齐旧仓 `l4d_tank_damage_announce/` 缺失的主统计源码） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-02` Tank 刷新音效提示](../tank_spawn_announce/README.md) · [`ANNE-GP-04` Tank 战绩统计](../tank_facts_announce/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-01-tank_damage_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-01-tank_damage_announce.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_tank_damage_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_damage_announce/l4d_tank_damage_announce.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d_tank_damage_announce.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_damage_announce/l4d_tank_damage_announce.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`l4d_tank_damage_announce.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d_tank_damage_announce.phrases.txt) |

## 核心功能与解耦设计说明

- **补齐旧仓历史遗漏并彻底解耦**：旧版 `sL4d2_plugins/l4d_tank_damage_announce` 目录内仅误存了刷新音效脚本，现已将完整的 2.0 版多人 Tank 伤害结算与刷新提示（`ANNE-GP-02`）彻底拆分为两个正交插件，可独立选装。
- **原生支持 8+ 多人生还者与多 Tank 同场**：针对电信多特战役服与多人药役环境设计，按每位 Tank 独立追踪各生还者的真实扣血贡献、百分比排序与存活秒数。
- **智能收尾与血量同步**：支持团灭时输出场上残存 Tank 的剩余生命值及各玩家已造成伤害，并可通过 `tank_damage_enable_healthset` 自动将生成的 Tank 血量对齐至 `z_tank_health`。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-01-tank_damage_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-01-tank_damage_announce.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d_tank_damage_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_damage_announce/l4d_tank_damage_announce.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d_tank_damage_announce` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `tank_damage_enable` | `1` | 是否在 Tank 死亡后输出生还者对 Tank 的伤害结算（`1`=开启，`0`=关闭） |
| `tank_damage_force_kill_announce` | `0` | Tank 被强制处死或自杀时是否仍输出伤害统计 |
| `tank_damage_print_livetime` | `1` | 是否在结算标题中显示该 Tank 的存活时长 |
| `tank_damage_failed_announce` | `1` | 生还者团灭时若在场仍有存活 Tank，是否播报其剩余血量与当前伤害统计 |
| `tank_damage_print_zero` | `1` | 是否在榜单中列出对 Tank 造成 0 伤害的生还者玩家 |
| `tank_damage_enable_healthset` | `1` | 是否在 Tank 生成时强制将其最大与当前生命值同步为 `z_tank_health` |
