# [ANNE-GP-30] 战役内鬼特感接管独立整合包 (`neigui_traitor`)

> **一句话定位**：经典独立版战役内鬼模式一体化插件（`AnneServer v6.53.1`）——无需切换服务端 `mp_gamemode` 为对抗，即可通过客户端模式欺骗让真人玩家在纯合作战役服中切入特感阵营、菜单选特感、预约接管 Tank，并内聚救援关幽灵刷出修复与管理员强制旁观菜单。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-30` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/neigui_traitor`） |
| **当前版本** | `6.53.1` |
| **作者 / 来源** | Anne, 彩笔, 我是派蒙啊 (`PaimonQwQ`), 东（SM 1.12 & `l4d2tools 1.3.4` 严格类型适配） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |
| **可选联动** | SourceMod 官方 `adminmenu`（自动向管理员菜单 `PlayerCommands` 挂载 `ForceSpec player` 强制旁观项）；若需跨服 MySQL 每日配额与模块化刷特体系，可对比选装现代解耦方案 [`ANNE-AI-01` (`infected_control`)](../../ai-spawn/infected_control/README.md) + [`ANNE-GP-31` (`anne_traitor_quota`)](../anne_traitor_quota/README.md) + [`ANNE-GP-33` (`versus_coop_mode`)](../versus_coop_mode/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压至 `left4dead2/` 即可） | [`ANNE-GP-30-neigui_traitor.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-30-neigui_traitor.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`NeiGuiserver.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/neigui_traitor/NeiGuiserver.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`NeiGuiserver.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/neigui_traitor/NeiGuiserver.sp) |

---

## 三、核心功能与架构选型说明

### 1. 核心特性
- **纯合作服双端 ConVar 视图分流（Client Gamemode Spoofing）**：服务端保持 `mp_gamemode "coop"`，同时通过 `SendConVarValue` 向生还者客户端下发 `"coop"`、向旁观与特感客户端下发 `"versus"`，从而在纯战役引擎下解锁真人特感幽灵态 UI、左键灵魂复活与技能瞄准提示。
- **内鬼特感阵营准入与兵种配额控制**：
  - 由 `l4d2_player_specials` 一键开关玩家特感功能（关闭时自动将场内特感玩家移回旁观）。
  - 对局出安全屋后禁止生还者中途叛变切入特感（防恶意卖队友），并严格按 `l4d_infected_limit` 与 `z_{smoker,boomer,hunter,spitter,jockey,charger}_limit` 校验特感总人数与单兵种上限。
  - 特感玩家阵亡后按 `versus_special_respawn_interval` 自动搜索/接管场上 AI 特感转为幽灵态并弹出 6 大特感选人菜单（`!cs` / `!c`）；同时清除 `WAIT_FOR_FINALE` 标志与 `m_ghostSawSurvivorsOutsideFinaleArea` 偏移，修复战役救援关特感玩家卡“等待救援开始”无法复活的经典问题。
- **Tank 预约接管与二控怒气管理**：
  - 特感玩家可在出克前输入 `!it` / `!playtank` / `!taketank` 预约接管下一只刷出的 Tank（或未预约时随机抽选在线特感玩家接管），支持一控掉怒气自动续满二控提醒、无视野掉怒气检测及二控耗尽自动转交 AI。
- **一体化开箱即用战役服管配套**：
  - 内置出安全屋自动发药/回满血/生还者给近战/Bot 配喷子与马格南、秒杀 Witch 奖励 `+15 HP`、补子弹 `!ammo`、被控防恶意秒切旁观（`!s` 延迟 `2.5s`）、8 人生还者角色模型切换菜单、无人在线自动重启清内存及 `sm_admin` 强制玩家旁观菜单（`ForceSpec`）。

### 2. 与现代解耦方案的选型对比
- **选装本插件 (`ANNE-GP-30`)**：适合希望**单 `.smx` 文件零数据库开箱即用**搭建传统“战役内鬼娱乐服”的服主（注意：由于本插件内置了进出服提示、出安全屋发药发枪、`!jg`/`!s`/`!inf` 切队及秒妹回血逻辑，**请勿与 `server_core`、`join_manager` 等同类服管模块同时混装**，以免指令与发枪逻辑重复）。
- **选装现代解耦套件 (`ANNE-AI-01` + `ANNE-GP-31` + `ANNE-GP-33`)**：适合多服集群运营、需要精细模块化组合以及 MySQL 跨服每日内鬼配额管理的服务器。

---

## 四、安装步骤

1. 确保服务器已安装 `left4dhooks`，且服务器运行在合作模式（存在 `l4d_infected_limit` 刷特 ConVar，如配合 `infected_control` 或其他多特刷特器）。
2. 下载 [`ANNE-GP-30-neigui_traitor.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-30-neigui_traitor.zip)，解压至服务端 `left4dead2/` 目录。
3. 在 `server.cfg` 中设置 `sm_cvar l4d2_player_specials 1` 开启玩家内鬼特感准入，重启服务器或执行 `sm plugins load NeiGuiserver`。

---

## 五、参数与指令（ConVars & Commands）

### 1. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_player_specials` | `0` | 是否允许真人玩家加入特感（内鬼）阵营：`1` = 开启内鬼模式；`0` = 禁止加入并将当前特感玩家移至旁观 |
| *(联动读取)* `l4d_infected_limit` | *(外部刷特插件提供)* | 限制同时在线的真人内鬼特感最大人数上限 |
| *(联动读取)* `versus_special_respawn_interval` | *(引擎 ConVar)* | 内鬼特感阵亡后等待复活/强制生成幽灵态的最大秒数 |
| *(联动读取)* `survivor_limit` | *(引擎 ConVar)* | 生还者满员上限判定阈值 |

### 2. 玩家与管理员指令

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `!inf` / `!team3` | 全体玩家 | 加入特感（内鬼）阵营（需 `l4d2_player_specials 1`，且生还者出安全屋后不可中途转特感） |
| `!cs` / `!c` / `!changeclass` | 场内玩家 | 特感幽灵态下打开 6 大特感兵种切换菜单；生还者存活状态下打开 8 代人物角色模型切换菜单 |
| `!it` / `!playtank` / `!taketank` | 特感玩家 | 在 Tank 刷出前预约接管下一只 Tank |
| `!jg` / `!join` | 全体玩家 | 加入生还者阵营并自动接管闲置 Bot |
| `!s` / `!spec` / `!away` | 全体玩家 | 切换至旁观者阵营（生还者处于被特感控制状态时禁止秒切，未受控时延迟 `2.5s` 切入） |
| `!team <1\|2\|3>` | 全体玩家 | 指定队伍编号切换阵营（`1=旁观`, `2=生还者`, `3=特感`） |
| `!ammo` | 生还者玩家 | 立即补满当前主武器后备弹药 |
| `sm_restartmap` | `ADMFLAG_GENERIC` | 重新加载当前地图 |
| `sm_restart` | `ADMFLAG_GENERIC` | 触发服务端进程重启（配合守护脚本自动拉起干净实例） |
