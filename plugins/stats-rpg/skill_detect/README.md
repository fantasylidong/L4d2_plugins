# [ANNE-STA-16] 高阶操作技巧判定与播报系统 (`skill_detect`)

> 一句话定位：模块化拆分的求生之路 2 高阶微操事件检测器（`l4d2_skill_detect.sp` + `tracking.sp` + `report.sp`），支持空爆、砍牛、断舌、秒妹、打碎 Tank 石头、高扑、死亡冲锋等全套判定与事件分发。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-16` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/skill_detect`） |
| **当前版本** | `1.1.3` |
| **作者 / 来源** | `Tabun`（Anne 多语言与性能优化版） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、8 语种翻译与 `l4d2_skill_detect.inc`） | [`ANNE-STA-16-skill_detect.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-16-skill_detect.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`l4d2_skill_detect.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/skill_detect/l4d2_skill_detect.smx) |
| **主入口源码 (`.sp` Raw)** | 审阅或二次开发（子模块位于 `l4d2_skill_detect/*.sp`） | [`l4d2_skill_detect.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/skill_detect/l4d2_skill_detect.sp) |
| **公共头文件 (`.inc` Raw)** | 供计分/成就插件监听 `OnSkeet`、`OnLevel`、`OnCrown` 等 20+ Forward | [`l4d2_skill_detect.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_skill_detect.inc) |

## 安装方法

1. 下载 [`ANNE-STA-16-skill_detect.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-16-skill_detect.zip) 解压覆盖至 `left4dead2/` 目录。
2. 执行 `sm plugins load l4d2_skill_detect`。

## 核心配置参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sm_skill_report_enable` | `0` | 是否开启公屏聊天高光技巧文字播报（`1`=开启；`0`=仅向其他插件派发 Forward） |
| `sm_skill_report_skeet` | `0` | 是否播报满血空爆 Hunter（Skeet） |
| `sm_skill_report_hurtskeet` | `0` | 是否播报残血空爆 Hunter（团队/非满血空爆） |
| `sm_skill_report_level` | `1` | 是否播报近战迎面一刀斩杀冲锋 Charger（Level） |
| `sm_skill_report_tonguecut` | `1` | 是否播报近战斩断 Smoker 舌头（Tongue Cut） |
| `sm_skill_report_crow` | `0` | 是否播报无伤秒杀 Witch（Crown） |
| `sm_skill_report_sc` / `sm_skill_report_scs` | `1` | 是否播报被拉/被控瞬间的极限自解（Self-Clear） |
| `sm_skill_report_rockskeet` | `1` | 是否播报击碎空中飞行的 Tank 石头 |
