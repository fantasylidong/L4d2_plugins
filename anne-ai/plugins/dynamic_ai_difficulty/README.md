# [ANNE-AI-15] 动态特感 AI 难度自适应与持久化 (`dynamic_ai_difficulty`)

> **定位**：根据在场生还者积分段位、推进表现与团灭次数动态分档调节特感 AI 强度参数集（0~6 档），支持通过 anne_db 跨局持久化与配置档热加载。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-15` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/dynamic_ai_difficulty`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | morzlee (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | `dbi.mysql (搭配 SRV-01 anne_db 与 STA-01 l4d_stats 实现跨服难度状态上报与按积分自适应)` |
| **关联模块** | `SRV-01` · `SRV-02` · `SRV-03` · `STA-01` · `ANNE-AI-01` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-15-dynamic_ai_difficulty.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-15-dynamic_ai_difficulty.zip) |
| **预编译二进制 (`annehappy_dynamic_ai_difficulty.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`annehappy_dynamic_ai_difficulty.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/dynamic_ai_difficulty/annehappy_dynamic_ai_difficulty.smx) |
| **插件源码 (`annehappy_dynamic_ai_difficulty.sp`)** | 代码审阅或二次开发 | [`annehappy_dynamic_ai_difficulty.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/dynamic_ai_difficulty/annehappy_dynamic_ai_difficulty.sp) |
| **配套翻译文件 (`annehappy_dynamic_ai_difficulty.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`annehappy_dynamic_ai_difficulty.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/annehappy_dynamic_ai_difficulty.phrases.txt) |
| **默认配置文件 (`dynamic_ai_difficulty.cfg`)** | 放入 `left4dead2/addons/sourcemod/configs/AnneHappy/dynamic_ai_difficulty.cfg` | [`dynamic_ai_difficulty.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/dynamic_ai_difficulty/dynamic_ai_difficulty.cfg) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **7 档精细化 AI 强度曲线（`dynamic_ai_difficulty.cfg`）**：随包附带完整 28KB 脱敏档位配置，对连跳速度、投石精度、冲锋反应、出舌距离等参数分档定义，新手局自动降压防劝退，高分车队自动拉满压迫感。
- **联动 `anne_cvar_shield` 与 `anne_team_preset`**：切换或卸载模式时干净还原基线 ConVar，绝不造成跨模式参数污染。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-15-dynamic_ai_difficulty.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-15-dynamic_ai_difficulty.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `annehappy_dynamic_ai_difficulty.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load annehappy_dynamic_ai_difficulty`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_aippm` | *(玩家/控制台命令)* | 显示当前动态 AI 难度和 PPM |
| `sm_aidiff` | *(管理员命令)* | sm_aidiff <0-6> 设置动态难度；0=自动，1-5=固定自动档，6=音理固定档 |
| `sm_aidiff_reload` | *(管理员命令)* | 重新读取难度配置并应用当前难度 |
| `ah_ai_dynamic_enable` | `"1"` | 是否启用动态 AI 难度 |
| `ah_ai_dynamic_check_interval` | `"5.0"` | 回合定档前，每隔多少秒从 l4d_stats 重试检查一次平均 PPM |
| `ah_ai_dynamic_ppm_normal` | `"30.89"` | 进入普通难度的 l4d_stats 平均 PPM 阈值 |
| `ah_ai_dynamic_ppm_hard` | `"43.23"` | 进入困难难度的 l4d_stats 平均 PPM 阈值 |
| `ah_ai_dynamic_ppm_expert` | `"63.70"` | 进入专家难度的 l4d_stats 平均 PPM 阈值 |
| `ah_ai_dynamic_ppm_extreme` | `"77.57"` | 进入极限难度的 l4d_stats 平均 PPM 阈值 |
| `ah_ai_dynamic_fixed_level` | `"0"` | 固定动态难度：0=自动，1=简单，2=普通，3=困难，4=专家，5=极限，6=音理 |
| `ah_ai_dynamic_use_quarter_stats` | `"0"` | 是否优先使用季度积分/季度时间计算玩家 PPM；当前季度数据失真时应关闭 |
| `ah_ai_dynamic_quarter_min_minutes` | `"300"` | 玩家本季度样本低于该分钟数时回退使用总积分 PPM |
| `ah_ai_dynamic_threshold_mode` | `"1"` | PPM 阈值来源：0=使用本 cfg 固定阈值，1=从数据库读取每日分位阈值 |
| `ah_ai_dynamic_threshold_max_age` | `"172800"` | 数据库阈值最大有效秒数；0=不检查过期，默认2天 |
| `ah_ai_dynamic_enforce_interval` | `"0.0"` | 难度锁定后每隔多少秒重刷当前档位 cvar；0=关闭，避免覆盖投票或手动 sm_cvar |
| `ah_ai_dynamic_tank_bhop_override` | `"-1"` | Tank 连跳覆盖：-1=跟随档位配置，0=强制关闭，1=强制开启 |
| `ah_ai_dynamic_survivor_max_incaps` | `"2"` | 动态难度应用时强制恢复的生还者最大倒地次数；-1=不处理 |
| `ah_ai_dynamic_announce` | `"1"` | 调档时是否在聊天框提示 |
| `ah_ai_dynamic_debug` | `"0"` | 是否输出动态难度调试日志 |
| `ah_ai_dynamic_current_level` | `"0"` | 当前回合动态难度：0=未定档，1=简单，2=普通，3=困难，4=专家，5=极限，6=音理 |
| `ah_ai_dynamic_current_mode` | `"0"` | 当前回合动态难度来源：0=自动，1=固定 |
| `ah_ai_dynamic_current_ppm` | `"0.0"` | 当前回合自动定档使用的平均个人 PPM；固定模式为 0 |
| `ah_ai_dynamic_current_locked` | `"0"` | 当前回合动态难度是否已经锁定 |
