# [ANNE-STA-14] 生还者回合 MVP 伤害与友伤结算播报 (`survivor_mvp`)

> 一句话定位：回合结束/团灭/过关时自动播报全队特感输出 MVP、清小僵尸贡献占比与友伤（黑枪）排行榜，支持多人多特与药役对抗双场景。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-14` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/survivor_mvp`） |
| **当前版本** | `0.3.5` |
| **作者 / 来源** | `Tabun`, `Artifacial`（Anne 多语言与多特适配） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `survivor_mvp.smx`、7 语种翻译与 `survivor_mvp.inc`） | [`ANNE-STA-14-survivor_mvp.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-14-survivor_mvp.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`survivor_mvp.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/survivor_mvp/survivor_mvp.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`survivor_mvp.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/survivor_mvp/survivor_mvp.sp) |
| **公共头文件 (`.inc` Raw)** | 供外部插件读取当局 MVP 统计数据 | [`survivor_mvp.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/survivor_mvp.inc) |

## 安装方法

1. 下载 [`ANNE-STA-14-survivor_mvp.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-14-survivor_mvp.zip) 解压覆盖至 `left4dead2/` 目录。
2. 执行 `sm plugins load survivor_mvp`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 | 说明 |
| --- | --- | --- |
| `sm_survivor_mvp_enabled` | `1` | 是否在回合结束时自动播报 MVP 汇总 |
| `sm_survivor_mvp_counttank` | `0` | 对 Tank 造成的伤害是否计入特感 MVP 评选（`0`=单独由 Tank 伤害插件统计） |
| `sm_survivor_mvp_countwitch` | `0` | 对 Witch 造成的伤害是否计入特感 MVP 评选 |
| `sm_survivor_mvp_showff` | `1` | 是否统计并播报生还者友伤（黑枪王）数据 |
| `sm_survivor_mvp_brevity` | `0` | 播报精简位掩码（`1`=隐藏特感，`2`=隐藏小尸，`4`=隐藏友伤，`32`=隐藏百分比） |
| `!mvp` / `!mvpme` / `!kills` | *(玩家指令)* | 随时在局内查看当前回合全队或个人的实时 MVP 与击杀占比 |
