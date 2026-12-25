# [ANNE-STA-13] 轻量特感与僵尸击杀数据统计面板 (`hit_statistics`)

> 一句话定位：仅 260 行源码、零第三方扩展依赖的轻量局内击杀与友伤统计查看小插件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-13` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/hit_statistics`） |
| **当前版本** | `2.2` |
| **作者 / 来源** | `Lin`, `Hoongdou` · Anne 多语言与性能优化维护版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外扩展依赖 |
| **互斥/选装提示** | 与 [`ANNE-STA-14` (`survivor_mvp`)](../survivor_mvp/README.md) 均提供 `!kills` 击杀查询指令，按喜好二选一即可 |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `HitStatistics.smx` 与 6 语种翻译文件） | [`ANNE-STA-13-hit_statistics.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-13-hit_statistics.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`HitStatistics.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/hit_statistics/HitStatistics.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`HitStatistics.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/hit_statistics/HitStatistics.sp) |

## 核心功能与安装方法

- 实时统计每位生还者的特感击杀、普通感染者击杀与爆头数据，支持公屏/私聊查看以及 SourceMod `!admin` 管理员菜单快捷播报。
- **安装方法**：下载 [`ANNE-STA-13-hit_statistics.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-13-hit_statistics.zip) 解压至 `left4dead2/` 目录，执行 `sm plugins load HitStatistics`。

## 核心指令（Commands）

| 指令 | 说明 |
| --- | --- |
| `!kills` / `sm_kills` | 查看全队生还者当前击杀统计排行 |
| `!killsme` / `sm_killsme` | 仅向自己显示个人详细击杀统计 |
