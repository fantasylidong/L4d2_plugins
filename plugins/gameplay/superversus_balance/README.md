# [ANNE-GP-40] 多人服 Tank 血量与尸潮动态缩放平衡器 (`superversus_balance`)

> 一句话定位：由东（`fantasylidong`）剥离全部底层生还者接管 SDKCall 的无签名精简版 SuperVersus，零 GameData 专注于 5+ 多人服的 Tank/特感血量、尸潮规模频率与额外医疗包动态平衡。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-40` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/superversus_balance`） |
| **当前版本** | `3.0` |
| **作者 / 来源** | DDRKhat, Marcus101RR, Merudo, Foxhound27, Senip, RainyDagger, Shao, 东 (`fantasylidong`) · 深度解耦精简版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码，**零 GameData 依赖** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外硬依赖（纯 SourceMod 标准库 `sourcemod` + `sdktools` 即可直接运行） |
| **可选联动** | `left4dhooks`（仅开启 `l4d_killreservation 1` 清理大厅预留或 `director_si_more 1` VScript 增刷特感时按需调用） · [`ANNE-GP-39` (`abm_multislot`)](../abm_multislot/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（无需任何 GameData 文件，直接解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-40-superversus_balance.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-40-superversus_balance.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_superversus_no_survivor_management.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/superversus_balance/l4d_superversus_no_survivor_management.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d_superversus_no_survivor_management.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/superversus_balance/l4d_superversus_no_survivor_management.sp) |

## 核心功能与解耦架构说明

- **彻底剥离生还者接管签名（零 GameData 永不随引擎更新失效）**：
  - 原版 `SuperVersus` 捆绑了 `LoadGameConfigFile("l4d_superversus")` 及 `RoundRespawn`、`SetHumanSpec`、`TakeOverBot` 等底层 SDKCall，不仅每次游戏引擎大更新容易因签名漂移崩服，还会与 `ABM`、`join` 或 Anne 八人真身份管理套件抢夺 Bot 接管权。
  - 本版本由 **东（`fantasylidong`）专门注释并剔除了全部生还者接管 SDKCall 与 `gamedata` 依赖**（如文件名 `no_survivor_management` 所示），将其解耦为一个**纯粹的多人难度与物资数值缩放器**，可安全挂载在任何多特/多人生还管理器之上。
- **按生还者超额人数动态缩放战斗强度**：当 `director_auto_difficulty 1` 开启且在场生还者超过 4 人时，按 `1 + 倍率 × (生还人数 - 4)` 自动放大 Tank 基础血量（分难度独立设定基准值）、特感血量、普通感染者尸潮单波规模及刷新频率。
- **开局与救援额外医疗包补齐**：支持在安全屋开局（`l4d_extra_first_aid`）、终局救援触发（`l4d_finale_extra_first_aid`）与生还者模式开局（`l4d_survival_extra_first_aid`）按第 5+ 名超额玩家人数自动在出生点刷出对应数量的急救包与弹药包。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-40-superversus_balance.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-40-superversus_balance.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：将 `l4d_superversus_no_survivor_management.smx` 直接放入 `left4dead2/addons/sourcemod/plugins/`（**无需安装任何 `.txt` gamedata**）。
3. 首次运行后自动生成 `cfg/sourcemod/l4d_superversus.cfg`；若服务器已有专门的进服选队插件（如 `join` 或 `ABM`），建议将 `l4d_autojoin 0`、`l4d_management 0` 关闭，仅保留 `director_*` 与 `l4d_extra_first_aid` 数值缩放功能。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 | 说明 |
| --- | --- | --- |
| `director_auto_difficulty` | `"1"` | 多人动态难度总开关（`1` = 根据超过 4 人的生还者数量自动缩放 Tank/尸潮/特感） |
| `director_tank_auto` | `"1"` | 是否启用 Tank 血量随生还者人数动态加成（需 `director_auto_difficulty 1`） |
| `director_tank_hpmulti` | `"0.25"` | 每超出 4 人 1 名生还者追加的 Tank 血量倍率：`基准血量 × (1 + multi × (N - 4))` |
| `tank_health_versus` / `expert` / `advanced` / `normal` / `easy` | `"6000.0"` / `"8000.0"` / `"8000.0"` / `"4000.0"` / `"3000.0"` | 对抗及合作四种难度下的 4 人基准 Tank 血量 |
| `director_ci_auto` / `director_ci_multi` | `"1"` / `"0.25"` | 是否开启尸潮数量动态缩放，以及每多 1 名生还者追加的尸潮倍率 |
| `director_horde_timers` | `"1"` | 尸潮倍率是否同步缩短定时尸潮（Mob / Mega Mob）的刷新间隔 |
| `ci_mob_spawn_min_size` / `max_size` / `finale_size` / `ci_mega_mob_size` | `"10.0"` / `"30.0"` / `"20.0"` / `"50.0"` | 4 人基准下的最小、最大、救援尸潮与大尸潮规模 |
| `ci_common_mob_limit_size` / `ci_background_mob_size` | `"30.0"` / `"20.0"` | 4 人基准下的同屏普感上限（`z_common_limit`）与环境游荡普感数量（`z_background_limit`） |
| `director_si_health_auto` / `director_si_hpmulti` | `"0"` / `"0.00"` | 是否启用普通特感血量随人数加成及对应倍率 |
| `si_smoker_health` / `hunter` / `boomer` / `spitter` / `jockey` / `charger` | `"250"` / `"250"` / `"50"` / `"100"` / `"325"` / `"600"` | 六大特感的 4 人基准血量 |
| `l4d_extra_first_aid` / `l4d_finale_extra_first_aid` / `l4d_survival_extra_first_aid` | `"1"` / `"1"` / `"0"` | 开局安全屋、终局救援启动、生还者模式是否为第 5+ 名生还者补刷额外急救包 |
| `l4d_give_ammo_pack` | `"0"` | 回合开始时是否为生还者自动发放升级弹药包 |
| `l4d_survivor_limit` / `l4d_infected_limit` / `l4d_static_minimum_survivor` | `"4"` / `"4"` / `"4"` | 生还者上限、对抗特感上限与静态最低生还者人数 |
| `l4d_autojoin` / `l4d_management` | `"2"` / `"1"` | 内置简易进服分队与 `!join` 指令开关（搭配外部 `join`/`ABM` 时建议均设为 `0`） |
| `l4d_killreservation` | `"0"` | 满人后是否调用 `left4dhooks` 的 `L4D_LobbyUnreserve` 解除大厅匹配锁定 |
| `sm_join` / `sm_survivor` / `sm_infected` / `sm_spectate` / `sm_afk` / `sm_teams` | 玩家指令 | 内置简易阵营切换面板指令（受 `l4d_management` 开关控制） |
