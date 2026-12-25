# [ANNE-GP-23] 无敌帧与友伤综合控制 (`godframes_control`)

> **一句话定位**：统一接管 L4D2 生还者解控后的假无敌帧时长、酸液/小尸附加保护、铁与石头怒气补偿，并内聚 `l4d2_survivor_ff` 近距/Bot 友伤回退与 `l4d2_shotgun_ff` 单喷弹丸友伤精细缩放。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-23` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/godframes_control`） |
| **当前版本** | `0.6.10` |
| **作者 / 来源** | Stabby, CircleSquared, Tabun, Visor, dcx, Sir, Spoon, A1m` · 东（Anne 热路径与 Hook 防叠加优化） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |
| **可选联动** | 对外暴露 `godframecontrol.inc`（`GiveClientGodFrames` Native 与 `L4D2_GodFrameRenderChange` Forward），可与 [`ANNE-GP-04` 被控起身时长控制](../getup_time_control/README.md) 等战斗插件协同 |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与公共头文件 `godframecontrol.inc`，解压至 `left4dead2/` 即可） | [`ANNE-GP-23-godframes_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-23-godframes_control.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_godframes_control_merge.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/godframes_control/l4d2_godframes_control_merge.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_godframes_control_merge.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/godframes_control/l4d2_godframes_control_merge.sp) |
| **公共头文件 (`.inc` Raw)** | 供第三方插件调用无敌帧接口（放入 `addons/sourcemod/scripting/include/`） | [`godframecontrol.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/godframecontrol.inc) |

---

## 三、核心功能与架构合一说明

本插件将竞技对抗与高难多特常用的三大伤害控制模块合并至单一 `OnTakeDamage` 流水线中，避免了多插件分别挂钩伤害回调产生的执行顺序冲突：

1. **精细化假无敌帧控制（Godframes Control）**：
   - 自动使引擎原生硬编码的 `InvulnerabilityTimer` 失效，改为按特感类型（Hunter / Jockey / Smoker / Charger）独立配置解控后的无敌帧秒数，并支持红色半透明发光渲染提示与 Bot 接管状态继承。
   - 支持按特感位掩码为 Spitter 酸液（`insect_swarm`）、普通感染者（`infected`）及 Charger 撞击硬直附加额外保护时长。
   - 支持配置 Tank 铁（`prop_physics` / `prop_car_alarm`）、Tank 石头（`tank_rock`）与 Witch 是否无视无敌帧，以及命中无敌帧目标时是否仍然正常重置 Tank 怒气（Frustration）。
2. **近距 / 笨比 Bot / 牛冲携带友伤回退（Undo FF）**：
   - 屏蔽被控期间承受的队友友伤以及纯 AI Bot 之间的互射伤害。
   - 支持按武器判定贴身重叠误伤回退（手枪/近战 `25u`、微冲/马格南 `30u`、单喷/猎枪 `37u`）、Charger 冲锋携带期间友伤免疫，以及生还者 Bot 突然横穿人类枪线（`friendly_fire` 事件判定 Bot 责任）时的血量/倒地次数回退与视角抖动屏蔽。
   - 支持配置友伤优先扣除实血比例（`l4d2_undoff_permdmgfrac`）。
3. **单发霰弹枪弹丸友伤归一化（Shotgun FF）**：
   - 按同帧命中的 T1 单喷（木喷 `weapon_pumpshotgun` / 铁喷 `weapon_shotgun_chrome`）弹丸数乘以系数并在 `[min, max]` 区间夹紧结算，消除原版贴脸一喷瞬秒满血队友的极端判定。
4. **Anne 优化改进**：
   - 增加 `g_bSurvivorHooked` 状态追踪，彻底修复玩家反复切队或 Bot 替换导致的 `SDKHook_OnTakeDamage` / `SDKHook_TraceAttack` 重复挂载问题，并将全部热路径 ConVar 缓存化。

---

## 四、安装步骤

1. **推荐方式**：下载 [`ANNE-GP-23-godframes_control.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-23-godframes_control.zip)，解压覆盖至服务端 `left4dead2/` 目录（请确保未同时加载旧版独立的 `l4d2_godframes_control.smx`、`l4d2_survivor_ff.smx` 或 `l4d2_shotgun_ff.smx`）。
2. **手动单文件安装**：将 `l4d2_godframes_control_merge.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
3. 重启服务器或执行 `sm plugins load l4d2_godframes_control_merge`。

---

## 五、核心参数与对外接口（ConVars & API）

### 1. 无敌帧与 Tank 怒气参数

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `gfc_godframe_glows` | `1` | 无敌帧期间是否将生还者渲染为红色半透明发光状态（`0` 关闭，`1` 开启） |
| `gfc_hunter_duration` | `2.1` | Hunter 扑倒解控后的无敌帧持续秒数（`0.0 ~ 3.0`） |
| `gfc_charger_duration` | `2.1` | Charger 锤地解控后的无敌帧持续秒数（`0.0 ~ 3.0`） |
| `gfc_jockey_duration` | `0.0` | Jockey 骑乘解控后的无敌帧持续秒数（`0.0 ~ 3.0`） |
| `gfc_smoker_duration` | `0.0` | Smoker 拉扯/绞杀解控后的无敌帧持续秒数（`0.0 ~ 3.0`） |
| `gfc_ff_min_time` | `0.3` | 解控后允许承受友伤前的最短保护时间（秒） |
| `gfc_spit_extra_time` | `0.7` | 针对 `gfc_spit_zc_flags` 指定特感解控后附加的酸液额外免伤秒数 |
| `gfc_spit_zc_flags` | `6` | 享受酸液额外保护的特感位掩码：`1=Hunter`, `2=Smoker`, `4=Jockey`, `8=Charger`（默认 `6` 即 Smoker+Jockey） |
| `gfc_common_extra_time` | `0.0` | 针对 `gfc_common_zc_flags` 指定特感解控后附加的小尸额外免伤秒数 |
| `gfc_common_zc_flags` | `0` | 享受小尸额外保护的特感位掩码：`1=Hunter`, `2=Smoker`, `4=Jockey`, `8=Charger` |
| `gfc_charger_stagger_extra_time` | `0.0` | 被 Charger 撞击震退后的额外保护秒数 |
| `gfc_charger_stagger_flags` | `0` | Charger 撞退额外保护生效对象：`1=小尸`, `2=酸液` |
| `gfc_hittable_override` | `1` | 是否允许 Tank 打铁/警报车始终无视无敌帧（`1` 无视，`0` 受保护） |
| `gfc_rock_override` | `0` | 是否允许 Tank 石头始终无视无敌帧（`1` 无视，`0` 受保护） |
| `gfc_witch_override` | `1` | 是否允许 Witch 攻击始终无视无敌帧（`1` 无视，`0` 受保护） |
| `gfc_hittable_rage_override` | `1` | Tank 打铁命中处于无敌帧的生还者时是否依然重置满怒气（`1` 允许，`0` 禁止） |
| `gfc_rock_rage_override` | `1` | Tank 石头命中处于无敌帧的生还者时是否依然重置满怒气（`1` 允许，`0` 禁止） |

### 2. 友伤回退与单喷友伤参数

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_undoff_enable` | `7` | 友伤回退功能位掩码（相加组合）：`1=贴身过近免伤`, `2=Charger 携带中免伤`, `4=Bot 抢枪线免伤`, `7=全部开启`, `0=关闭` |
| `l4d2_undoff_blockzerodmg` | `7` | 零伤害友伤副作用屏蔽掩码：`4=Bot 射中人类屏蔽准星上跳`, `2=全难度屏蔽零伤友伤语音与统计`, `1=除简单难度外屏蔽`, `0=关闭` |
| `l4d2_undoff_permdmgfrac` | `1.0` | 友伤优先扣除永久实血的比例（`0.0 ~ 1.0`，`1.0` 表示优先扣实血） |
| `l4d2_shotgun_ff_enable` | `1` | 是否启用 T1 单喷友伤缩放模块（`1` 开启，`0` 关闭） |
| `l4d2_shotgun_ff_multi` | `0.5` | 单喷每颗命中弹丸的友伤乘数 |
| `l4d2_shotgun_ff_min` | `1.0` | 单次单喷友伤最低伤害下限（`0` 不限制） |
| `l4d2_shotgun_ff_max` | `6.0` | 单次单喷友伤最高伤害上限（`0` 不限制） |

### 3. 公共 Native 与 Forward（`godframecontrol.inc`）

- `native void GiveClientGodFrames(int client, float time, int zclass);` — 主动赋予指定存活生还者 `time` 秒假无敌帧与发光状态。
- `forward void L4D2_GodFrameRenderChange(int client);` — 当生还者无敌帧发光结束恢复正常渲染时触发，便于发光轮廓/皮肤插件同步重绘。
