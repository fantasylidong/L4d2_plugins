# [FIX-03] 生还者 Bot 战斗与救援行为增强修复 (`survivor_bot_fix`)

> 一句话定位：全面改善生还者 AI Bot 救队友缓慢、不推飞扑 Hunter/Jockey、贴脸打爆 Boomer、不打 Tank 石头与秒妹失误等痛点；定制版 `1.10` 版加入 13.3Hz 索敌缓存节流与按需开关联动。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `FIX-03` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/survivor_bot_fix`） |
| **插件文件名** | `l4d2_sb_fix.sp` → `l4d2_sb_fix.smx` |
| **当前版本** | `1.10` |
| **作者 / 来源** | DingbatFlat, HarryPotter · 东 (`AnneHappy`) 性能优化与联动适配 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | SourceMod 内置 `sdktools`、`sdkhooks`（编译含 `colors.inc`） |
| **多语言翻译** | `translations/{.,chi,zho,jp,ko,vi}/l4d2_sb_fix.phrases.txt`（共 6 语言） |
| **配置文件** | 自动生成 `cfg/sourcemod/l4d2_sb_fix.cfg`；注册运行时库 `l4d2_sb_fix` |
| **关联项目** | [`EXT-05` (`l4d2_bot_perf_guard`)](../../../extensions/l4d2_bot_perf_guard/README.md) · [`EXT-03` (`l4d2_shove_fixes`)](../../../extensions/l4d2_shove_fixes/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 6 语种翻译文件，解压覆盖至 `left4dead2/`） | [`FIX-03-survivor_bot_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/FIX-03-survivor_bot_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_sb_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/survivor_bot_fix/l4d2_sb_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_sb_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/survivor_bot_fix/l4d2_sb_fix.sp) |
| **中文翻译 (`.phrases.txt` Raw)** | 简体中文翻译文件（`addons/sourcemod/translations/chi/`） | [`chi/l4d2_sb_fix.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/l4d2_sb_fix.phrases.txt) |

## 核心功能与 定制增强说明

1. **八大生还者 Bot 战术能力增强**：
   - **极速解救被控队友**：支持远距离精准点射或近身右键推开控人特感（可按 Smoker / Jockey / Hunter 分级配置推救范围与换弹途中强推）。
   - **空推飞扑特感（Deadstop）**：自动侦测迎面扑来的 Hunter 与 Jockey 并按可配概率/距离实施右键空推。
   - **防炸近身 Boomer**：在 `sb_fix_si_ignore_boomer_range`（默认 `200`）内优先推开贴脸 Boomer 而非开枪打爆糊队友一脸胆汁。
   - **拦截 Tank 投掷巨石与集火调度**：自动瞄准击碎飞来的 `tank_rock`，并支持配置特感与 Tank 同场时的集火优先级。
   - **霰弹枪控距秒妹（Witch）**：持喷子面对暴怒 Witch 时自动控制最佳开火距离区间（`70 ~ 300`），提高 AI 秒妹成功率。
   - **主武器弹尽前禁切副武器** & **倒地期间智能自卫射击**。
2. **定制版 `1.10` 核心优化**：
   - **13.3Hz 索敌结果缓存（`BotScanCache`, `SB_SCAN_INTERVAL = 0.075s`）**：消除原版在每个 `OnPlayerRunCmd` Tick（100Hz）全实体遍历造成的严重 CPU 尖峰，在多特同屏时大幅降低服务端帧耗时。
   - **去除聊天刷屏 & 按需开关兼容**：移除出门刷屏文字仅保留提示音效；源码默认 `sb_fix_enabled "0"`（方便药役投票按需开启并与 RPG 零消费/无辅助积分判定精准联动；常驻开启的战役服只需在 `cfg/sourcemod/l4d2_sb_fix.cfg` 中将 `sb_fix_enabled` 设为 `1` 即可，支持 `0 → 1` 热开启立即补选目标 Bot）。

## 安装方法

1. **推荐完整包安装**：下载 [`FIX-03-survivor_bot_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/FIX-03-survivor_bot_fix.zip)，解压覆盖至 `left4dead2/` 目录。
2. **启用增强**：打开首次运行自动生成的 `left4dead2/cfg/sourcemod/l4d2_sb_fix.cfg`，将 `sb_fix_enabled` 设为 `"1"`（若配合投票菜单按需开启，则保持默认 `"0"` 由投票 cfg 控制）。
3. 重启服务器或执行 `sm plugins load l4d2_sb_fix`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `sb_fix_enabled` | `0` | 插件总开关（`0`=关闭，`1`=启用；常驻服请在 `l4d2_sb_fix.cfg` 改为 `1`） |
| `sb_fix_select_type` | `0` | 增强哪些生还者 Bot：`0`=全部 Bot，`1`=出安全门随机抽取 N 名，`2`=按角色名指定 |
| `sb_fix_select_number` | `1` | 当 `sb_fix_select_type 1` 时随机抽取增强的 Bot 数量 |
| `sb_fix_select_character_name` | `""` | 当 `sb_fix_select_type 2` 时指定的生还者角色名列表 |
| `sb_fix_dont_switch_secondary` | `1` | 主武器子弹打光前禁止频繁切换副武器（`0`=否，`1`=是） |
| `sb_fix_help_enabled` | `1` | 是否优先解救被特感控住的队友（`1`=启用） |
| `sb_fix_help_range` | `1200` | 搜索与开枪解救被控队友的最大距离（`1 ~ 3000`） |
| `sb_fix_help_shove_type` | `2` | 近身推救覆盖兵种：`0`=不推救，`1`=仅 Smoker，`2`=Smoker+Jockey，`3`=含 Hunter |
| `sb_fix_help_shove_reloading` | `0` | 换弹期间若被控队友在近处是否主动上前推救 |
| `sb_fix_ci_enabled` / `sb_fix_ci_range` | `1` / `500` | 普通丧尸清理开关与索敌射程（`1 ~ 2000`） |
| `sb_fix_ci_melee_allow` / `sb_fix_ci_melee_range` | `1` / `160` | 是否允许使用近战武器清尸潮及近战挥砍触发距离 |
| `sb_fix_si_enabled` / `sb_fix_si_range` | `1` / `500` | 特感主动索敌开关与射程（`1 ~ 3000`） |
| `sb_fix_si_ignore_boomer` / `sb_fix_si_ignore_boomer_range` | `1` / `200` | 队友附近存在近身 Boomer 时停止开枪改为推开的距离阈值 |
| `sb_fix_tank_enabled` / `sb_fix_tank_range` | `1` / `1200` | Tank 索敌开关与开火距离（`1 ~ 3000`） |
| `sb_fix_si_tank_priority_type` | `0` | 特感与 Tank 同时在射程内时的优先级（`0`=最近目标，`1`=优先特感，`2`=优先 Tank） |
| `sb_fix_bash_enabled` | `1` | 自动右键空推飞扑中的 Hunter / Jockey 总开关 |
| `sb_fix_bash_hunter_chance` / `sb_fix_bash_hunter_range` | `100` / `145` | 空推飞扑 Hunter 的触发概率（`%`）与判定距离 |
| `sb_fix_bash_jockey_chance` / `sb_fix_bash_jockey_range` | `100` / `125` | 空推飞扑 Jockey 的触发概率（`%`）与判定距离 |
| `sb_fix_rock_enabled` / `sb_fix_rock_range` | `1` / `700` | 自动射击打碎 Tank 飞石开关与射程 |
| `sb_fix_witch_enabled` / `sb_fix_witch_range` | `1` / `1500` | 射击已暴怒 Witch 的开关与射程（另有 `sb_fix_witch_range_incapacitated`=`1000`、`sb_fix_witch_range_killed`=`0`） |
| `sb_fix_witch_shotgun_control` | `1` | 持霰弹枪对付 Witch 时控制最佳开火距离（`sb_fix_witch_shotgun_range_min`=`70` ~ `max`=`300`） |
| `sb_fix_prioritize_ownersmoker` | `1` | 优先反击正在拉自己的 Smoker |
| `sb_fix_incapacitated_enabled` | `1` | 启用倒地状态下的辅助自卫索敌逻辑 |
| `sb_fix_debug` | `0` | 调试状态打印开关（`0`=关闭，`1`=开启） |
