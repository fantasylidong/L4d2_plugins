# [ANNE-AI-08] Anne 3.0 Hunter 截击飞扑与空中姿态对齐 AI (`ai_hunter2`)

> **定位**：基于 Actions 状态机与运动学截击解算的第三代主力 Hunter AI：支持提前量高速飞扑、折线蹬墙/侧跳防空爆及可选 SourceScramble 空中扑击速度对齐。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-08` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_hunter2`） |
| **当前版本** | `2026.12.06` |
| **作者 / 来源** | 夜羽真白, AnneHappy (morzlee) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | `sourcescramble (Linux 下启用 anne_ai_hunter_align 空中扑击速度对齐，Windows 或缺失时自动安全跳过)`、`ANNE-EXT-02 (anne_nextbot >= 1.4.1)` |
| **关联模块** | `ANNE-EXT-02` · `ANNE-EXT-04` · `ANNE-AI-02` · `ANNE-AI-26` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-08-ai_hunter2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-08-ai_hunter2.zip) |
| **预编译二进制 (`ai_hunter_2.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_hunter_2.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_hunter2/ai_hunter_2.smx) |
| **插件源码 (`ai_hunter_2.sp`)** | 代码审阅或二次开发 | [`ai_hunter_2.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_hunter2/ai_hunter_2.sp) |
| **配套 GameData (`anne_ai_hunter_align.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`anne_ai_hunter_align.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_ai_hunter_align.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 NextBot/Actions 状态机特感 AI 系列**（需搭配 [`ANNE-EXT-04 actions_anne`](../../../extensions/actions_anne/README.md)，推荐同装 [`ANNE-EXT-02 anne_nextbot`](../../../extensions/anne_nextbot/README.md)）；若服务器不安装自定义 C++ `actions` 扩展，请改选 `ANNE-AI-19..27` 轻量纯 SourcePawn 系列（**同一兵种切勿 3.0 与 2.0 同时加载**）。

- **目标运动速度平滑外推截击（`ai_hunter_intercept.inc` + `ai_target_velocity.inc`）**：实时采样生还者移动速度矢量，解算三维飞扑提前量与俯仰角，大幅降低高速横移落空率。
- **准星防空爆规避与跨平台优雅降级**：被生还者准星锁定时自动触发横向变向飞扑；可选的 `anne_ai_hunter_align` 内存补丁在 Windows 或未装 `sourcescramble` 时自动静默跳过，核心 AI 跨平台完整可用（无 `actions` 扩展环境请选 [`ANNE-AI-26 ai_hunter_classic`](../ai_hunter_classic/README.md)）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-08-ai_hunter2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-08-ai_hunter2.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_hunter_2.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_hunter_2`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_hunter_fast_pounce_distance` | `"1000.0"` | hunter 开始进行快速突袭的距离 |
| `ai_hunter_vertical_angle` | `"7.0"` | hunter 突袭的垂直角度不会超过这个大小（度） |
| `ai_hunter_angle_mean` | `"10.0"` | 由随机数生成的基本角度 |
| `ai_hunter_angle_std` | `"20.0"` | 与基本角度允许的偏差范围 |
| `ai_hunter_straight_pounce_distance` | `"200.0"` | hunter 允许直扑的范围 |
| `ai_hunter_aim_offset` | `"75.0"` | 与目标水平角度在这一范围内且在直扑范围外，ht 不会直扑 |
| `ai_hunter_no_sight_pounce_range` | `"300.0,250.0"` | 不可见目标允许飞扑的范围（水平,垂直；0 代表该维度禁用） |
| `ai_hunter_no_sign_pounce_range` | `""` | 兼容旧名（非空时覆盖 ai_hunter_no_sight_pounce_range） |
| `ai_hunter_back_vision` | `"0"` | hunter 在空中背对生还者视角的概率(%)，0=禁用 |
| `ai_hunter_melee_first` | `"300.0,1000.0"` | 每次准备突袭时是否先按右键（最小,最大距离；0=禁用） |
| `ai_hunter_high_pounce` | `"400"` | 高度差超过该值时可直接高扑（单位：Hammer 坐标 Z） |
| `ai_hunter_wall_detect_distance` | `"-1.0"` | 视线前方墙体检测的射线长度；-1 关闭 |
| `ai_hunter_angle_diff` | `"3"` | 随机侧飞时左右累计次数差的上限 |
| `ai_hunter_intercept` | `"1"` | 1=按弹道反解起扑方向（算提前量、重力和高度差），0=沿用旧的直线+随机转角 |
| `ai_hunter_intercept_side` | `"20.0"` | 开启反解时侧飞改为瞄目标身侧的最大横向偏移（单位），0=不侧飞 |
| `ai_hunter_pounce_align` | `"1"` | 1=启用扑中对齐修复（跳过 UpdatePounce 速度归零并仅在扑中期间同步位置/速度，不闪烁发光），0=关闭 |
| `ai_hunter_action_reflex` | `"1"` | 启用原生 Actions OnShoved/OnStuck 事件反射（被推拉距变向与受卡脱困，无 actions.ext 自动降级） |
