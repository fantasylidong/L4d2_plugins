# [ANNE-AI-14] 特感爬梯速度增强与防堵梯卡死 (`ai_ladder_boost`)

> **定位**：按兵种提升 AI（及可选真人）特感爬梯速度并处理梯顶卡顿，缩短高台地图特感上下梯暴露活靶子时间。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-14` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/ai_ladder_boost`） |
| **当前版本** | `1.1.5` |
| **作者 / 来源** | AiMee, morzlee · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-01` · `ANNE-AI-13` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-14-ai_ladder_boost.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-14-ai_ladder_boost.zip) |
| **预编译二进制 (`l4d2_ai_ladder_boost.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_ai_ladder_boost.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/ai_ladder_boost/l4d2_ai_ladder_boost.smx) |
| **插件源码 (`l4d2_ai_ladder_boost.sp`)** | 代码审阅或二次开发 | [`l4d2_ai_ladder_boost.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/ai_ladder_boost/l4d2_ai_ladder_boost.sp) |
| **配套翻译文件 (`l4d2_ai_ladder_boost.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`l4d2_ai_ladder_boost.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_ai_ladder_boost.phrases.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **分兵种爬梯倍率控制**：可针对 Tank、Charger、Boomer、Spitter、Smoker、Hunter、Jockey 分别调节爬梯速度倍率与适用范围，避免高处防守点因梯子过长导致特感排队送死。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-14-ai_ladder_boost.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-14-ai_ladder_boost.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `l4d2_ai_ladder_boost.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load l4d2_ai_ladder_boost`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_ladder_debug` | *(管理员命令)* | 显示插件调试信息 |
| `sm_ladder_status` | *(管理员命令)* | 显示所有玩家状态 |
| `l4d2_ladder_boost_enabled` | `"1"` | 启用未被生还者看见时的AI特感爬梯加速 (0=禁用, 1=启用) |
| `l4d2_ladder_boost_multiplier` | `"4.0"` | 普通AI特感未被看见时的爬梯速度倍数 |
| `l4d2_ladder_boost_detection` | `"0"` | 检测方法 (0=威胁感知+射线, 1=传统FOV+射线) |
| `l4d2_ladder_boost_cooldown` | `"3.0"` | 被看见后禁用未视野加速的冷却时间(秒) |
| `l4d2_ladder_boost_use_sdkhook` | `"1"` | 兼容旧配置：已停用，AI特感固定使用Timer检测 |
| `l4d2_ladder_boost_debug` | `"0"` | 调试模式 (0=关闭, 1=基本调试, 2=详细调试) |
| `l4d2_ai_ladder_boost` | `"1"` | 兼容旧l4d2_si_ladder_booster：AI特感在梯子上固定加速 |
| `l4d2_pz_ladder_boost` | `"0"` | 兼容旧l4d2_si_ladder_booster：已停用，真人特感不会获得加速 |
| `l4d2_boost_multiplier` | `"2.5"` | 普通AI特感的基础爬梯倍数，被看见及冷却期间使用 |
| `l4d2_ladder_boost_tank` | `"1"` | 是否允许该通用插件加速Tank爬梯 |
| `l4d2_ladder_boost_tank_multiplier` | `"3.2"` | AI Tank的固定爬梯速度倍数 |
| `l4d2_climb_anim_boost` | `"1"` | 是否由该插件处理AI Tank翻越/爬小障碍动画加速 |
| `l4d2_si_climb_anim_rate` | `"3.2"` | 兼容旧配置：普通AI特感仅进行梯子移动加速，不再修改翻越动画速度 |
| `l4d2_tank_climb_anim_rate` | `"3.5"` | Tank 高翻越动画播放倍速（1.0=原速） |
| `l4d2_tank_low_climb_anim_rate` | `"2.5"` | Tank 低翻越动画播放倍速（1.0=原速） |
| `l4d2_tank_ladder_anim_rate` | `"1.0"` | Tank 梯子动画播放倍速；真实爬梯速度由 m_flLaggedMovementValue 控制 |
| `l4d2_ladder_boost_clamp_exit_speed` | `"1"` | 特感离开梯子时将水平速度限制到当前走路速度，防止爬梯加速带出 |
