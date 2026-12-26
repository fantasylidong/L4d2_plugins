# [GP-21] 战役导演多特刷特解锁器 (DirSpawn + MaxSpecial Unlock) (`dirspawn`)

> **定位**：面向战役 / 写实 / 绝境模式的原生导演节奏多特刷特器，通过 SourceScramble 解锁 Coop 引擎硬编码 3 特上限，保留原汁原味导演波次感。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `GP-21` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/dirspawn`） |
| **当前版本** | `1.6.2` |
| **作者 / 来源** | morzlee (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)`、`sourcescramble (启用 dirspawn_unlock_maxspecial 解锁战役 3 特上限时必需)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-01` · `GP-11` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`GP-21-dirspawn.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/GP-21-dirspawn.zip) |
| **预编译二进制 (`l4d2_dirspawn.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_dirspawn.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/dirspawn/l4d2_dirspawn.smx) |
| **插件源码 (`l4d2_dirspawn.sp`)** | 代码审阅或二次开发 | [`l4d2_dirspawn.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/dirspawn/l4d2_dirspawn.sp) |
| **配套 GameData (`infected_control.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`infected_control.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/infected_control.txt) |
| **配套翻译文件 (`l4d2_dirspawn.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`l4d2_dirspawn.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_dirspawn.phrases.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **方向一·通用原生导演多特刷特器（`GP-21`）**，无需安装任何私有 C++ 扩展即可直接搭配纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../hardsi_core_2/README.md) 开箱即用，也可驱动方向二的 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）。

- **战役 / 写实模式最佳拍档**：与药役强压定时刷特的 `ANNE-AI-01 (infected_control)` 不同，`dirspawn` 保留 Valve 导演系统（AIDirector）的高潮/缓和自然节奏，同时通过 `infected_control.txt` 中的 `CDirector::GetMaxPlayerZombies` 补丁突破战役模式最多 3 只特感的引擎死锁。
- **与动态备弹插件无缝配合**：可搭配 `GP-11 (dynamic_ammo)` 按特感强度自动缩放战役弹药补给。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`GP-21-dirspawn.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/GP-21-dirspawn.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d2_dirspawn.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d2_dirspawn`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_dirspawn_apply` | *(管理员命令)* | sm_dirspawn_apply [总特] [间隔] - 立即应用设置 |
| `sm_dirspawn_genkv` | *(管理员命令)* | sm_dirspawn_genkv [min] [max] - 生成均衡每类上限KV文件到 dirspawn_kv_path |
| `dirspawn_enable` | `"1"` | 启用导演特感控制（0/1） |
| `dirspawn_count` | `"4"` | 并发特感总数（cm_MaxSpecials） |
| `dirspawn_interval` | `"35"` | 特感复活间隔 cm_SpecialRespawnInterval（秒） |
| `dirspawn_dominator_limit` | `"-1"` | DominatorLimit（-1=自动=dirspawn_count） |
| `dirspawn_apply_on_roundstart` | `"1"` | 回合开始自动应用（0/1） |
| `dirspawn_apply_delay` | `"1.0"` | 回合开始首次应用延迟（秒） |
| `dirspawn_kv_enable` | `"1"` | 是否使用KV设置每类上限（0/1） |
| `dirspawn_kv_path` | `"cfg/sourcemod/dirspawn_si_limits.cfg"` | 每类上限KV文件路径 |
| `dirspawn_limit_style` | `"0"` | 每类上限分配：0=KV/均衡 1=Not0721 2=Not0721 community2 |
| `dirspawn_dps_si_limit` | `"10"` | Not0721 分配中 Spitter+Boomer 的数量限制 |
| `dirspawn_verbose` | `"1"` | 服务器日志详细（0/1） |
| `dirspawn_active_challenge` | `"1"` | 设置 ActiveChallenge/Aggressive/Assault 标志（0/1） |
| `dirspawn_unlock_maxspecial` | `"1"` | 解锁COOP 3特上限（需sourcescramble+gamedata） |
| `dirspawn_allow_si_with_tank` | `"1"` | 坦克在场是否允许刷特（0=禁刷，1=允许并存） |
| `dirspawn_relax_enable` | `"1"` | 是否保留导演 Relax 阶段（0=按 Not0721 源服方式压掉 Relax） |
| `dirspawn_relax_min` | `"30"` | Relax最小（秒） |
| `dirspawn_relax_max` | `"45"` | Relax最大（秒） |
| `dirspawn_lock_tempo` | `"0"` | 锁节奏（0/1） |
| `dirspawn_relax_off_battlefield_respawn` | `"2"` | Relax 关闭时 director_special_battlefield_respawn_interval |
| `dirspawn_relax_off_initial_delay_max` | `"1"` | Relax 关闭时 director_special_initial_spawn_delay_max |
| `dirspawn_relax_off_initial_delay_max_extra` | `"2"` | Relax 关闭时 director_special_initial_spawn_delay_max_extra |
| `dirspawn_relax_off_initial_delay_min` | `"0"` | Relax 关闭时 director_special_initial_spawn_delay_min |
| `dirspawn_relax_off_finale_offer` | `"1"` | Relax 关闭时 director_special_finale_offer_length |
| `dirspawn_relax_off_original_offer` | `"1"` | Relax 关闭时 director_special_original_offer_length |
| `dirspawn_initial_min` | `"30"` | 首刷最小延迟（秒） |
| `dirspawn_initial_max` | `"60"` | 首刷最大延迟（秒） |
| `dirspawn_relax_auto` | `"0"` | 自动根据 interval 调整 Relax/Lock（0/1） |
| `dirspawn_relax_kmin` | `"0.75"` | RelaxMin = kmin * interval |
| `dirspawn_relax_kmax` | `"1.10"` | RelaxMax = kmax * interval |
| `dirspawn_relax_floor` | `"0"` | RelaxMin 下限（秒） |
| `dirspawn_relax_ceil` | `"120"` | RelaxMax 上限（秒） |
| `dirspawn_lock_tempo_threshold` | `"6"` | interval≤阈值时自动 LockTempo=1（秒） |
| `dirspawn_initial_auto` | `"0"` | 自动根据 interval 调整首刷延迟（0/1） |
| `dirspawn_initial_kmin` | `"0.80"` | 首刷最小 = ikmin * interval |
| `dirspawn_initial_kmax` | `"1.00"` | 首刷最大 = ikmax * interval |
| `dirspawn_auto_enable` | `"0"` | 启用人数自适应（只改总特）（0/1） |
| `dirspawn_auto_count_mode` | `"1"` | 计数模式：0=全部真人 1=仅生还 2=生还+感染（不含观察） |
| `dirspawn_auto_base_count` | `"6"` | 4名真人时的基线总特 |
| `dirspawn_auto_per_player_add` | `"1"` | 每多1名真人 +特 |
| `dirspawn_auto_min_count` | `"1"` | 总特最小值 |
| *(其余 5 项细分参数)* | - | 详见源码 `CreateConVar` 定义或首次加载后自动生成的配置 |
