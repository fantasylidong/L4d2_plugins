# [ANNE-SRV-43] Confogl 竞技与多特模式配置管理框架 (`confoglcompmod`)

> **定位**：L4D2 药役对抗（ZoneMod / NextMod / Apex）与 Anne 多特合作（AnneHappy / AllCharger / Alone / 1vHT）统一依赖的底层模式生命周期、ConVar 锁定、地图坐标库与物资管控核心框架。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-43` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/confoglcompmod`） |
| **当前版本** | `2.6.1` |
| **作者 / 来源** | Confogl Team, A1m`, `AnneHappy` · Anne 兼容框架构建版 |
| **编译平台** | 跨平台含双端签名（`Linux / Windows` SMX 字节码 + 双端 `left4dhooks.l4d2.txt` \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks` 及 `gamedata/left4dhooks.l4d2.txt`） |
| **可选协同依赖** | [`ANNE-SRV-02` (`anne_cvar_shield`)](../anne_cvar_shield/README.md)（投票参数免被模式重载覆盖） · [`ANNE-SRV-42` (`confogl_autoloader`)](../confogl_autoloader/README.md)（冷启动自动加载默认配置） |
| **关联模块** | [`ANNE-SRV-02` (`anne_cvar_shield`)](../anne_cvar_shield/README.md) · [`ANNE-SRV-32` (`specrates`)](../specrates/README.md) · [`ANNE-SRV-37` (`player_count_unload_mode`)](../player_count_unload_mode/README.md) · [`ANNE-SRV-42` (`confogl_autoloader`)](../confogl_autoloader/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、`confogl.inc`、`left4dhooks.l4d2.txt`、`mapinfo.txt`、`saferoominfo.txt` 与 6 语种翻译，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-43-confoglcompmod.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-43-confoglcompmod.zip) |
| **预编译二进制 (`confoglcompmod.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`confoglcompmod.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/confoglcompmod/confoglcompmod.smx) |
| **主入口源码 (`confoglcompmod.sp`)** | 主入口源码（17 个功能子模块位于同目录 `confoglcompmod/`） | [`confoglcompmod.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/confoglcompmod/confoglcompmod.sp) |
| **公共头文件 (`confogl.inc`)** | 供上层插件调用 `LGO_IsMatchModeLoaded`、`LGO_BuildConfigPath`、`LGO_GetMapValue*` 等 Native | [`confogl.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/confogl.inc) |
| **地图配置数据 (`mapinfo.txt`)** | 官方与常用地图路程/安全屋/实体移除数据（放入 `addons/sourcemod/configs/l4d2lib/mapinfo.txt`） | [`mapinfo.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/l4d2lib/mapinfo.txt) |
| **安全屋坐标库 (`saferoominfo.txt`)** | 安全屋边界字典（放入 `addons/sourcemod/configs/saferoominfo.txt`） | [`saferoominfo.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/saferoominfo.txt) |
| **多语言翻译 (`confoglcompmod.phrases.txt`)** | 基础翻译文件（完整 `chi/zho/jp/ko/vi` 多语种见 `.zip` 包） | [`confoglcompmod.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/confoglcompmod.phrases.txt) |

## 核心功能与模块化子系统说明

`confoglcompmod` 将 17 个内聚功能模块编译为单一高性能核心二进制，同时对外注册 `confogl` 插件库：

1. **MatchMode 模式切换与目录隔离 (`ReqMatch.sp` / `configs.sp`)**：
   - 管理 `cfg/cfgogl/<配置名>/` 下的 `confogl.cfg`、`confogl_plugins.cfg`、`sharedplugins.cfg` 加载与 `confogl_off.cfg` 卸载，驱动 `!match` 投票选模式、`sm_forcematch` 强制切模式与 `sm_resetmatch` 卸载恢复。
   - 同步维护 `sv_tags` 自定义标签（`customtags.sp`），便于列表检索与 `confogl_autoloader` 幂等识别。
2. **服务端 ConVar 锁定与客户端 CVar 合规巡检 (`CvarSettings.sp` / `ClientSettings.sp`)**：
   - 通过 `confogl_addcvar` / `confogl_setcvars` 在对局期间锁定服务端核心参数，并提供 `!cvarsettings` / `!cvardiff` 公开透明核查当前参数差异。
   - 通过 `confogl_trackclientcvar` 检查客户端违规网络/画面参数并自动警告或踢出。
3. **MapInfo 地图数据服务与物资/Boss 规范化 (`MapInfo.sp` / `WeaponInformation.sp` / `ItemTracking.sp` / `BossSpawning.sp`)**：
   - 原生提供 `LGO_IsMapDataAvailable`、`LGO_IsEntityInSaferoom`、`LGO_GetMapValueInt/Float/Vector/String` 等全套 Native，支撑计分系统、Tank/Witch 同坐标刷新锁定、安全屋与地图医疗包/T2 武器替换限流。
4. **对抗体验增强子模块**：
   - 内置灵魂态特感快速传送至生还者附近（`GhostWarp.sp` / `!warptosurvivor`）、Tank 登场灵魂态控制与救援克移除（`GhostTank.sp`）、水域额外减速（`WaterSlowdown.sp`）、大厅预约释放（`UnreserveLobby.sp`）及口令保护（`PasswordSystem.sp`）。

## 安装方法

1. **前置条件**：确保服务端已安装 `left4dhooks` 扩展。
2. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-43-confoglcompmod.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-43-confoglcompmod.zip)，解压覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`configs/` 与 `translations/`），并准备 `cfg/cfgogl/<你的模式>/` 与 `addons/sourcemod/configs/matchmodes.txt`。
3. **加载生效**：重启服务器或执行 `sm plugins load confoglcompmod`。

## 核心参数与指令清单（ConVars & Commands）

> 注：Confogl 内部所有通过 `CreateConVarEx` 注册的业务参数均带有 `confogl_` 前缀。

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `confoglcompmod/*.sp`） |
| --- | --- | --- |
| `sm_match` (`!match`) | 玩家指令 | 打开 `matchmodes.txt` 模式选择菜单或直接发起指定模式加载投票 |
| `sm_forcematch` / `sm_fm <cfg> [map]` | 管理员指令 (`ADMFLAG_CONFIG`) | 无需投票立即强制加载指定 `cfgogl/<cfg>` 模式（可选同时切图） |
| `sm_forcechangematch` / `sm_fchmatch <cfg>` | 管理员指令 (`ADMFLAG_CONFIG`) | 在已激活模式状态下平滑热切换至另一套 Confogl 配置 |
| `sm_resetmatch` | 管理员指令 (`ADMFLAG_CONFIG`) | 强制卸载当前已激活的 MatchMode 并执行 `confogl_off.cfg` 还原默认状态 |
| `sm_killlobbyres` | 管理员指令 (`ADMFLAG_BAN`) | 手动清除当前服务器 Steam 大厅匹配预约绑定 |
| `confogl_cvarsettings` / `confogl_cvardiff` | 控制台公开指令 | 列出当前 Confogl 锁定的全部服务端 ConVar 或被外部改动过的差异项 |
| `confogl_clientsettings` | 控制台公开指令 | 列出当前 Confogl 强制校验的客户端 CVar 范围规则 |
| `confogl_addcvar` / `confogl_setcvars` / `confogl_resetcvars` | 服务端配置指令 | 在 `confogl.cfg` 中添加、开始锁定或重置受管服务端 ConVar |
| `confogl_trackclientcvar` / `confogl_startclientchecking` | 服务端配置指令 | 在 `confogl.cfg` 中注册客户端参数合法区间并启动定时检查 |
| `confogl_lock_boss_spawns` | `"1"` | 锁定上下半场 Tank 与 Witch 在完全相同的坐标点生成 |
| `confogl_boss_unprohibit` | `"1"` | 允许在原版默认禁刷 Boss 的章节生成 Tank / Witch |
| `confogl_remove_escape_tank` | `"1"` | 移除救援载具到达阶段刷出的救援 Tank |
| `confogl_replace_tier2` / `confogl_limit_tier2` | `"1"` | 安全屋与地图沿途 T2 主武器替换或数量限制开关 |
| `confogl_replace_startkits` / `confogl_replace_finalekits` | `"1"` | 将起点安全屋与救援关医疗包替换为止痛药 |
| `confogl_remove_map_health` | `"0"` | 移除全图医疗包、止痛药与电击器（特殊硬核模式使用） |
| `confogl_waterslowdown` / `confogl_slowdown_factor` | `"1"` / `"0.90"` | 启用涉水额外减速及其移速倍率系数（`1.00` 为原版） |
| `confogl_match_killlobbyres` | `"1"` | 加载 MatchMode 后自动解除 Steam 大厅预约防止满位被锁 |
