# [ANNE-STA-09] Veterans 玩家游戏时长准入与旁观门禁 (`veterans_gatekeeper`)

> 一句话定位：消费 `Veterans_Get` 接口的独立游戏时长准入策略执行器，支持高手服最低门槛、萌新服最高上限、防挂机两周净时长、Steam 群组豁免以及“仅限旁观 / 踢出封禁”双模式。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-09` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/veterans_gatekeeper`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | `Soroush Falahati`, 东 (`fantasylidong`) · 原创解耦模块 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需前置插件** | [`ANNE-STA-08` (`veterans_core`)](../veterans_core/README.md) **或** [`ANNE-STA-10` (`veterans_steamworks`)](../veterans_steamworks/README.md)（二选一提供 `Veterans_Get` 数据源） |
| **可选联动** | [`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md)（校验本服累计时长门槛） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `veterans_gatekeeper.smx` 与多语言翻译） | [`ANNE-STA-09-veterans_gatekeeper.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-09-veterans_gatekeeper.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`veterans_gatekeeper.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/veterans_gatekeeper/veterans_gatekeeper.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`veterans_gatekeeper.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/veterans_gatekeeper/veterans_gatekeeper.sp) |

## 核心功能与解耦优势

- **后端无关（同时兼容 `ripext` 与 `SteamWorks` 数据源）**：通过标准 `veterans.inc` Native 读取时长数据，无论底层选用 `ANNE-STA-08` 还是 `ANNE-STA-10` 均无缝工作。
- **五维时长规则支持**：
  1. `sm_veterans_mintotal`：最低 Steam 总时长（分钟）；
  2. `sm_veterans_minreal`：最低 L4D2 实际对局时长（分钟，有效识别挂主界面刷时长账号）；
  3. `sm_veterans_mintotalminuslastweeks`：扣除最近两周后的最低历史时长（分钟）；
  4. `sm_veterans_minServertotal`：最低本服累计游玩时长（分钟）；
  5. `sm_veterans_maxtotal`：最高 Steam 总时长上限（分钟，设为 `>0` 秒变**新手保护专服**，防高时长老手炸鱼）。
- **柔性旁观 vs 刚性踢出**：`sm_veterans_action 0` 允许未达标玩家进服观战学习但拦截加入生还者/特感队伍；`sm_veterans_action 1` 执行踢出或短时封禁。

## 安装方法

1. 先安装并配置好 [`ANNE-STA-08` (`veterans_core`)](../veterans_core/README.md) 或 [`ANNE-STA-10` (`veterans_steamworks`)](../veterans_steamworks/README.md)。
2. 下载 [`ANNE-STA-09-veterans_gatekeeper.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-09-veterans_gatekeeper.zip) 解压覆盖至 `left4dead2/`。
3. 在 `cfg/server.cfg` 中设置你需要的时长门槛（单位为**分钟**，默认全为 `0` 不拦截）。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 | 说明 |
| --- | --- | --- |
| `sm_veterans_gate_enable` | `1` | 门禁总开关（`0`=暂停拦截，`1`=启用拦截） |
| `sm_veterans_action` | `1` | 未达标处置：`0`=强制旁观禁止上场，`1`=踢出或临时封禁 |
| `sm_veterans_bantime` | `10` | `sm_veterans_action 1` 时的封禁分钟数（`0`=仅踢出不封禁） |
| `sm_veterans_mintotal` | `0` | 最低 Steam 总游玩时长（分钟，`0`=不限制） |
| `sm_veterans_minreal` | `0` | 最低 Steam 真实对局时长（分钟，`0`=不限制） |
| `sm_veterans_mintotalminuslastweeks` | `0` | 扣除最近两周后的最低总时长（分钟，`0`=不限制） |
| `sm_veterans_minServertotal` | `0` | 最低本服累计游玩时长（分钟，`0`=不限制） |
| `sm_veterans_maxtotal` | `0` | 最高总游玩时长上限（分钟，`>0` 用于萌新服，`0`=不限制） |
| `sm_veterans_excludeprivileged` | `1` | 是否自动豁免管理员 |
| `sm_veterans_excludereservedslots` | `1` | 是否自动豁免预留通道权限玩家 |
| `sm_veterans_excludegroupmember` | `1` | 是否豁免本服 Steam 群组成员免于被踢出 |
| `sm_veterans_excludegroupmemberplay` | `1` | 时长未达标的群组成员是否允许上场游玩（`0`=免踢但仅限旁观） |
| `sm_veterans_exclude <STEAM_1:...>` | *(管理员指令)* | 将指定玩家 SteamID 加入永久免检白名单 `data/veterans_exclude.txt` |
| `sm_veterans_include <STEAM_1:...>` | *(管理员指令)* | 将指定玩家 SteamID 从免检白名单移除 |
