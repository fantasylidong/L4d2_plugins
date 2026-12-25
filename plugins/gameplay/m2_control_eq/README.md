# [ANNE-GP-26] 右键推击惩罚与特感被推冷却控制 (`m2_control_eq`)

> **一句话定位**：精确接管生还者推开 Hunter / Jockey / Smoker 时的右键推击冷却惩罚，封堵特感硬直结束瞬发二次扑咬或喷吐，并新增 `l4d2_m2_boomer_only` 独立模式适配多特合作服。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-26` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/m2_control_eq`） |
| **当前版本** | `1.18-anne` |
| **作者 / 来源** | Jahze, Visor, A1m`, Forgetest, Harry · 东（Anne 新增 `l4d2_m2_boomer_only` 多特合作适配） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |
| **可选联动** | [`ANNE-GP-25` AI Boomer 真人瞬时射线喷吐补丁](../boomer_human_vomit/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压至 `left4dead2/` 即可） | [`ANNE-GP-26-m2_control_eq.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-26-m2_control_eq.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_m2_control_eq.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/m2_control_eq/l4d2_m2_control_eq.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_m2_control_eq.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/m2_control_eq/l4d2_m2_control_eq.sp) |

---

## 三、核心功能与 Anne 定制说明

1. **防瞬发反扑 / 瞬喷（Anti-Instant Repounce & Vomit）**：
   - 监听 `L4D_OnCancelStagger` 与 `L4D_OnCancelStagger_Post`，在特感被推硬直结束的瞬间改写其 `m_customAbility` 实体的 `m_nextActivationTimer`：
     - **Hunter**：强制施加 `z_pounce_crouch_delay` 冷却，杜绝空推（Deadstop）落地瞬间 0 帧反扑。
     - **Jockey**：施加 `z_leap_interval`（并补偿被提前打断的剩余硬直时间），防止被推后无缝连骑。
     - **Boomer**：施加 `l4d2_m2_boomer_block_vomit_delay` 秒喷吐延迟（弥补 `l4d2_boomer_shenanigans` 仅延迟到硬直刚结束即立刻喷脸的问题）。
2. **生还者右键推击惩罚累进（Shove Penalty Control）**：
   - 自适应当前游戏模式（战役/生还者读取 `z_gun_swing_coop_{min,max}_penalty`，对抗/清道夫读取 `z_gun_swing_vs_{min,max}_penalty`），在未扎肾上腺素时对推开 Hunter、Jockey、Smoker 的生还者精确叠加 `m_iShovePenalty` 与 `m_flNextShoveTime`，防止无限右键连推废掉特感。
3. **Anne 多特合作模式解耦开关（`l4d2_m2_boomer_only`）**：
   - 多特战役服通常希望保留生还者流畅的右键推击手感，但又需要防止 AI Boomer 被推退后刚出硬直就瞬喷糊脸；开启 `l4d2_m2_boomer_only 1` 后，插件将**仅启用 Boomer 被推硬直后的喷吐延迟**，完全不改动生还者推击次数惩罚及 Hunter/Jockey 技能计时器。

---

## 四、安装步骤

1. 确保服务器已安装 `left4dhooks`。
2. 下载 [`ANNE-GP-26-m2_control_eq.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-26-m2_control_eq.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d2_m2_control_eq`。

---

## 五、核心参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_m2_boomer_only` | `0` | **Anne 专属开关**：`1` = 仅启用 Boomer 被推后的喷吐延迟（不修改生还者右键推击惩罚与其他特感冷却，推荐多特合作服开启）；`0` = 启用完整对抗推击惩罚与全特感硬直冷却控制 |
| `l4d2_m2_boomer_block_vomit_delay` | `1.0` | Boomer 被推硬直结束后额外禁止喷吐的冷却时间（秒，`0` 为不延迟） |
| `l4d2_m2_hunter_penalty` | `1` | 生还者每推中一次 Hunter 增加的右键疲劳惩罚层数 |
| `l4d2_m2_jockey_penalty` | `1` | 生还者每推中一次 Jockey 增加的右键疲劳惩罚层数 |
| `l4d2_m2_smoker_penalty` | `1` | 生还者每推中一次 Smoker 增加的右键疲劳惩罚层数 |
