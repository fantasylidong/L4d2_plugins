# [ANNE-STA-15] 对抗实时高光与回合战况统计 (`realtime_stats`)

> 一句话定位：免数据库的单局对抗/药役实时战斗表现统计插件（原 `l4d2_stats.sp`，与持久化排行榜 `ANNE-STA-01` `l4d_stats` 互不冲突）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-15` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/realtime_stats`） |
| **当前版本** | `1.2.3` |
| **作者 / 来源** | `Griffin`, `Philogl`, `Sir`, `A1m` · 多语言翻译适配版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外扩展依赖 |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `l4d2_stats.smx` 与 8 语种翻译文件） | [`ANNE-STA-15-realtime_stats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-15-realtime_stats.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`l4d2_stats.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/realtime_stats/l4d2_stats.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_stats.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/realtime_stats/l4d2_stats.sp) |

## 核心功能与安装方法

- 专注竞技对抗（ZoneMod / NextMod 等）单局实时战况跟踪（无数据库依赖），可与细粒度技巧判定插件 [`ANNE-STA-16` (`skill_detect`)](../skill_detect/README.md) 及 [`ANNE-STA-14` (`survivor_mvp`)](../survivor_mvp/README.md) 搭配使用。
- **安装方法**：下载 [`ANNE-STA-15-realtime_stats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-15-realtime_stats.zip) 解压覆盖至 `left4dead2/` 目录，执行 `sm plugins load l4d2_stats`。
