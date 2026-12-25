# [ANNE-FIX-15] 多人同角色电击器复活错位与失效修复 (`defib_fix`)

> 一句话定位：将每个 `survivor_death_model` 死亡模型精确绑定到阵亡玩家的真实 UserID，彻底解决 5+ 多人同角色服务器中“同角色尚有他人存活导致电击器读条完毕无法拉人”与“电击器拉错其他死亡玩家”的原版缺陷；Anne `2.1.0` 版实现仅在电击结算瞬间按需挂载 `GetPlayerByCharacter` Detour，平时零 CPU 开销。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-15` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/defib_fix`） |
| **插件文件名** | `Defib_Fix.sp` → `Defib_Fix.smx` |
| **当前版本** | `2.1.0` |
| **作者 / 来源** | Lux · AnneHappy 稀疏动态 Detour 降耗版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks` |
| **配套文件** | [`gamedata/defib_fix.txt`](../../../gamedata/defib_fix.txt) · 公共头文件 [`include/Defib_Fix.inc`](../../../include/Defib_Fix.inc)（暴露 `L4D2_OnSurvivorDeathModelCreated` 回调） |
| **多人服配套推荐** | [`ANNE-FIX-14` 多人 Charger 冲锋碰撞修复](../charger_collision_patch/README.md) · [`ANNE-FIX-19` 多人闲置错绑修复](../survivor_afk_fix/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、`gamedata/defib_fix.txt` 与 `Defib_Fix.inc`，解压至 `left4dead2/`） | [`ANNE-FIX-15-defib_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-15-defib_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`Defib_Fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/defib_fix/Defib_Fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`Defib_Fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/defib_fix/Defib_Fix.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名文件（放入 `addons/sourcemod/gamedata/`） | [`defib_fix.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/defib_fix.txt) |
| **公共头文件 (`.inc` Raw)** | 供依赖 `L4D2_OnSurvivorDeathModelCreated` 的插件使用 | [`Defib_Fix.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/Defib_Fix.inc) |

## 核心功能与 Anne 增强说明

1. **死亡尸体与阵亡玩家 1:1 精确绑定**：
   - 原版 L4D2 电击器完成读条（`CItemDefibrillator::OnActionComplete`）时调用 `CTerrorPlayer::GetPlayerByCharacter(character)` 查找要复活的玩家。在 5+ 多人生还者房间中，若地上躺着 A 玩家的 Nick 尸体，而场上还有另一名存活的 Nick，引擎查到存活者后直接判定无需复活导致电击器白读条失效！
   - 本插件通过拦截 `CSurvivorDeathModel::Create` 记录每具尸体对应的阵亡玩家 UserID（并修正尸体生成坐标与广播 `L4D2_OnSurvivorDeathModelCreated` Forward），在电击完成时精准返回该尸体原主人（若原主已退服则按同角色阵亡玩家 → 一二代内部角色索引映射 → 任意阵亡生还者顺序优雅回退），当全员均已存活时自动清理多余残留尸体。
2. **Anne `2.1.0` 核心热路径优化（窗口期按需开关 Detour）**：
   - `CTerrorPlayer::GetPlayerByCharacter` 是引擎在语音对话、导演系统与 UI 更新中极高频调用的底层热点函数！
   - 上游原版全程常驻 Detour 该函数；Anne `2.1.0` 改为**平时完全关闭该全局 Detour**，仅在 `CItemDefibrillator::OnActionComplete` 的 `Pre → Post` 极短执行窗口内引用计数式开启（并附带 `RequestFrame` 异常断栈安全兜底释放），日常战斗期间开销降为 **0**！

## 安装方法

1. 确保服务器已安装 `DHooks` 扩展。
2. 下载 [`ANNE-FIX-15-defib_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-15-defib_fix.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load Defib_Fix`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `defib_fix_version` | `2.1.0` | 只读版本号标识（插件加载即自动接管电击器逻辑，无需额外配置） |
