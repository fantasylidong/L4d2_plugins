# [ANNE-GP-28] Smoker 拖拽伤害间隔与首跳伤害控制 (`smoker_drag_interval`)

> **一句话定位**：通过底层 `CTerrorPlayer->m_tongueDragDamageTimer` 偏移精确接管 Smoker 舌头拖拽阶段的扣血间隔与首跳伤害，并内置 `alonemode` 单人模式绞杀伤害保护联动。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-28` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/smoker_drag_interval`） |
| **当前版本** | `1.0-anne` |
| **作者 / 来源** | Visor, Sir, A1m` · 东（Anne 单人 `alonemode` 绞杀伤害联动适配） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 配套 `gamedata/l4d2_si_ability.txt`（含双端 `CTerrorPlayer->m_tongueDragDamageTimer` 偏移） |
| **可选联动** | [`ANNE-GP-27` Smoker 秒解冷却控制](../tongue_timer/README.md) · [`ANNE-GP-29` 1vAI 单人训练辅助](../1vai_training/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与双端 `l4d2_si_ability.txt`，解压至 `left4dead2/` 即可） | [`ANNE-GP-28-smoker_drag_interval.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-28-smoker_drag_interval.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_smoker_drag_damage_interval_zone.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/smoker_drag_interval/l4d2_smoker_drag_damage_interval_zone.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_smoker_drag_damage_interval_zone.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/smoker_drag_interval/l4d2_smoker_drag_damage_interval_zone.sp) |
| **GameData 偏移 (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/`（双端 `l4d2_si_ability.txt`） | [`l4d2_si_ability.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_si_ability.txt) |

---

## 三、核心功能与 Anne 适配说明

1. **填补引擎缺失的拖拽扣血间隔 ConVar**：
   - 原版 L4D2 仅开放了悬空/到位绞杀阶段的伤害间隔 `tongue_choke_damage_interval`，而舌头命中后把人往回拖行（Dragging）阶段的扣血计时器 `m_tongueDragDamageTimer` 被引擎硬编码锁死。
   - 本插件在 `tongue_grab` 及拖拽持续期间直接改写 `m_tongueDragDamageTimer` 的 `m_duration`（`+4`）与 `m_timestamp`（`+8`），实现与 `tongue_choke_damage_interval` 体验一致的原生级 `tongue_drag_damage_interval` 参数控制。
2. **自定义首跳伤害时机与数值**：
   - 支持通过 `tongue_drag_first_damage_interval` 与 `tongue_drag_first_damage` 单独设定舌头刚缠住生还者后第一跳伤害的触发延迟与扣血量（例如竞技模式用于平衡秒砍舌/秒推的容错窗口）。
3. **Anne 单人模式（`alonemode`）联动保护**：
   - L4D2 引擎在某些状态切换时会擅自重置 `tongue_choke_damage_amount`；插件自动挂钩该官方 ConVar，在常规团队模式（`alonemode 0`）下将其锁定为 `1`，在单人孤胆模式（`alonemode 1`）下自动锁定为 `10` 以确保单人被拉扣血自动解控逻辑稳定触发、不会卡死在舌头上。

---

## 四、安装步骤

1. 下载 [`ANNE-GP-28-smoker_drag_interval.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-28-smoker_drag_interval.zip)，解压覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/l4d2_smoker_drag_damage_interval_zone.smx` 与 `gamedata/l4d2_si_ability.txt`）。
2. 重启服务器或执行 `sm plugins load l4d2_smoker_drag_damage_interval_zone`。

---

## 五、核心参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `tongue_drag_damage_interval` | *(继承当前 `tongue_choke_damage_interval`)* | Smoker 舌头拖拽生还者过程中的周期扣血间隔（秒） |
| `tongue_drag_first_damage_interval` | `-1.0` | 舌头命中后触发第一跳拖拽伤害的延迟秒数（`< 0.0` 统一沿用 `tongue_drag_damage_interval`；`0.0` 禁用首跳特殊延迟） |
| `tongue_drag_first_damage` | `3.0` | 当启用 `tongue_drag_first_damage_interval`（`>= 0`）时，第一跳施加的总伤害值 |
| `alonemode` | `0` | 单人模式联动标记：`0` = 常规团队模式（锁定 `tongue_choke_damage_amount = 1`）；`1` = 单人 Alone 模式（锁定 `tongue_choke_damage_amount = 10` 配合单人扣血解控） |
