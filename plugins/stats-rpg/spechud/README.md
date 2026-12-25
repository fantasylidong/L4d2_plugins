# [ANNE-STA-18] 竞技旁观者全局战术面板与 Tank HUD (`spechud`)

> 一句话定位：专为旁观解说与特感阵营打造的左侧 Panel 战术信息面板（`!spechud` / `!tankhud`），Anne 增强版额外支持实时追踪 AI Tank 当前锁定的仇恨生还者目标。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-18` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/spechud`） |
| **当前版本** | `3.10.3` |
| **作者 / 来源** | `Visor`, `Forgetest`（Anne 适配 AI Tank 选靶追踪与多特合作兼容） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、`builtinvotes` |
| **可选软依赖 (`#undef REQUIRE_PLUGIN`)** | `readyup`、`pause`、`l4d2_boss_percents`、`l4d2_hybrid_scoremod`、`l4d_tank_control_eq`、`l4d_target_override`、`lerpmonitor`、`witch_and_tankifier` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `spechud.smx` 与 8 语种翻译文件） | [`ANNE-STA-18-spechud.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-18-spechud.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`spechud.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/spechud/spechud.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`spechud.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/spechud/spechud.sp) |

## 核心功能与安装方法

- **全局观战一览无余**：实时呈现生还者主副武器、弹药、实血/虚血、药包携带情况、玩家 Lerp/Ping、双方特感复活倒计时、比分加成（ScoreMod）及当前在场 Tank 的血量、怒气/燃烧倒计时与**AI Tank 实时追击目标**。
- **安装方法**：下载 [`ANNE-STA-18-spechud.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-18-spechud.zip) 解压覆盖至 `left4dead2/` 目录，执行 `sm plugins load spechud`。

## 核心指令（Commands）

| 指令 | 说明 |
| --- | --- |
| `!spechud` / `sm_spechud` | 旁观者开启或关闭左侧全局战术 HUD 面板 |
| `!tankhud` / `sm_tankhud` | 特感/旁观者开启或关闭 Tank 专属状态小面板 |
