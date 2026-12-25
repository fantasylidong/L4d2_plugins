# [ANNE-FIX-14] 多人同角色 Charger 冲锋碰撞与击飞修复 (`charger_collision_patch`)

> 一句话定位：彻底修复 5+ 多人生还者服务器中因存在重复角色索引（`m_survivorCharacter` 相同）导致 Charger 冲锋只撞飞同角色第一人、穿过其余同名生还者的引擎位掩码缺陷，并拦截对被抓目标的非法二次撞击扣血与重复撞击音效刷屏。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-14` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/charger_collision_patch`） |
| **插件文件名** | `Charger_Collision_patch.sp` → `Charger_Collision_patch.smx` |
| **当前版本** | `2.0.1` |
| **作者 / 来源** | Lux · AnneHappy 动态音效钩子降耗与稳定性加固版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks`、`sourcescramble` |
| **配套 GameData** | [`gamedata/charger_collision_patch.txt`](../../../gamedata/charger_collision_patch.txt)（含 Linux & Windows 双端签名） |
| **多人服配套推荐** | [`ANNE-FIX-15` 多人电击器修复 (`defib_fix`)](../defib_fix/README.md) · [`ANNE-FIX-19` 多人闲置修复 (`survivor_afk_fix`)](../survivor_afk_fix/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata/charger_collision_patch.txt`，解压至 `left4dead2/`） | [`ANNE-FIX-14-charger_collision_patch.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-14-charger_collision_patch.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`Charger_Collision_patch.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/charger_collision_patch/Charger_Collision_patch.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`Charger_Collision_patch.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/charger_collision_patch/Charger_Collision_patch.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名文件（放入 `addons/sourcemod/gamedata/`） | [`charger_collision_patch.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/charger_collision_patch.txt) |

## 核心功能与 Anne 增强说明

1. **突破 4 角色位掩码碰撞上限**：
   - 原版 L4D2 的 `CCharge::HandleCustomCollision` 按生还者角色编号（0~3，而非客户端实体索引 1~32）记录已撞击位掩码。在 8 人/12 人多特合作服中，一旦 Charger 先撞飞了 1 号 Nick，路径上其余所有扮演 Nick 的玩家都会被引擎直接忽略穿身而过。
   - 本插件通过 `SourceScramble` 修补 `CCharge::HandleCustomCollision()::MarkSurvivor`，改由插件内部按客户端索引独立维护 `m_MarkHit[MAXPLAYERS+1]`。
2. **精确物理击飞与防重复扣血（`DHooks` `ThrowImpactedSurvivor`）**：
   - 对首次被撞飞的旁侧生还者先调用 `CBaseEntity::SetAbsVelocity({0,0,0})` 归零原速度再施加击飞冲量，防止叠加移动速度飞出地图外；同一趟冲锋再次擦碰同一旁侧生还者时仅保留物理推开而不再重复扣除撞击血量，并严禁对当前抓在手里的 `m_carryVictim` 误结算撞飞伤害。
3. **Anne `2.0.1` 动态音效钩子降耗**：
   - 仅在场上确实有 Charger 处于冲锋状态（`g_ActiveCharges > 0`）时动态注册 `AddNormalSoundHook(ImpactSNDHook)` 过滤 `0.1s` 内的重复 `charger_smash` 音效，冲锋结束立即调用 `RemoveNormalSoundHook` 摘除全局音效钩子，平时开销为零！

## 安装方法

1. 确保服务器已安装 `DHooks` 与 `SourceScramble` 扩展。
2. 下载 [`ANNE-FIX-14-charger_collision_patch.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-14-charger_collision_patch.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load Charger_Collision_patch`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `charger_collision_patch_version` | `2.0.1` | 只读版本号标识（插件加载即自动生效，无需额外配置） |
