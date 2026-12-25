# [ANNE-AI-07] Anne 3.0 Smoker 掩体拉扯与横移规避 AI (`ai_smoker3`)

> **定位**：基于 Actions 状态机的第三代 Smoker AI：支持准星规避横移连跳、高处/视野边缘瞬拉、被砍断舌后自动寻找掩体脱战等高级策略。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-07` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_smoker3`） |
| **当前版本** | `1.0.1.8` |
| **作者 / 来源** | 夜羽真白, AnneHappy (morzlee) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ANNE-EXT-04 (actions >= 3.7.6-anne.2)`、`left4dhooks (dhooks)` |
| **可选加速 / 协同** | `ANNE-EXT-02 (anne_nextbot >= 1.4.1)`、`ANNE-EXT-03 (anne_spawn_accel)` |
| **关联模块** | `ANNE-EXT-02` · `ANNE-EXT-04` · `ANNE-AI-02` · `ANNE-AI-25` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-07-ai_smoker3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-07-ai_smoker3.zip) |
| **预编译二进制 (`ai_smoker3.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_smoker3.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_smoker3/ai_smoker3.smx) |
| **插件源码 (`ai_smoker3.sp`)** | 代码审阅或二次开发 | [`ai_smoker3.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_smoker3/ai_smoker3.sp) |
| **配套 GameData (`l4d2_ai_smoker3.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_ai_smoker3.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ai_smoker3.txt) |
| **配套 GameData (`l4d2_ai_charger3.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_ai_charger3.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ai_charger3.txt) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Anne 3.0 NextBot/Actions 状态机特感 AI 系列**（需搭配 [`ANNE-EXT-04 actions_anne`](../../../extensions/actions_anne/README.md)，推荐同装 [`ANNE-EXT-02 anne_nextbot`](../../../extensions/anne_nextbot/README.md)）；若服务器不安装自定义 C++ `actions` 扩展，请改选 `ANNE-AI-19..27` 轻量纯 SourcePawn 系列（**同一兵种切勿 3.0 与 2.0 同时加载**）。

- **视野边缘出舌与断舌掩体撤退**：实时检测生还者准星朝向，通过横向连跳绕开直瞄火力线；出舌未中或被秒砍进入冷却时自动切入撤退躲藏状态而非原地罚站。
- **双端 GameData 支持**：配套 `l4d2_ai_smoker3.txt` 与 `l4d2_ai_charger3.txt` 均含 Linux 与 Windows 签名；无 `actions` 扩展环境可选用 [`ANNE-AI-25 ai_smoker_classic`](../ai_smoker_classic/README.md)。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-07-ai_smoker3.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-07-ai_smoker3.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_smoker3.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_smoker3`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `ai_smoker3_bhop` | `"1"` | 是否允许Smoker进行连跳操作 |
| `ai_smoker3_bhop_no_vision` | `"1"` | 是否允许无目标视野情况下进行连跳操作 |
| `ai_SmokerBhopSpeed` | `"120"` | 连跳加速度 |
| `ai_smoker3_bhop_min_speed` | `"200"` | 允许连跳的最小速度 |
| `ai_smoker3_bhop_max_speed` | `"1000"` | 连跳时的最大速度 |
| `ai_smoker3_bhop_min_dist` | `"75"` | 允许连跳的最小距离, 与目标距离小于这个值不允许连跳 |
| `ai_smoker3_bhop_max_dist` | `"9999"` | 允许连跳的最大距离, 与目标距离大于这个值时不允许连跳 |
| `ai_smoker3_bhop_side_minang` | `"15.0"` | 连跳时连跳方向最小左右侧偏角度 |
| `ai_smoker3_bhop_side_maxang` | `"30.0"` | 连跳时连跳方向最大左右侧偏角度 |
| `_ai_smoker3_bhop_nvis_maxang` | `"75.0"` | 无生还者视野时速度向量与视角前向向量在这个角度范围内, 允许连跳 |
| `ai_smoker3_airvec_modify_degree` | `"50.0"` | 在空中速度方向与自身到目标方向角度超过这个值进行速度修正 |
| `ai_smoker3_airvec_modify_degree_max` | `"105.0"` | 在空中速度方向与自身到目标方向角度超过这个值不进行速度修正 |
| `ai_smoker3_airvec_modify_interval` | `"0.3"` | 空中速度修正间隔 |
| `ai_smoker3_jump_pull` | `"0"` | 是否允许 Smoker 已在空中时主动吐舌；不额外强制起跳，原连跳逻辑照常 |
| `ai_smoker3_pull_back_vision` | `"0"` | 是否允许Smoker拉人时视角转向背后 |
| `ai_smoker3_anti_retreat` | `"0"` | 是否防止Smoker无技能时逃跑 (将无技能逃跑改为追击) |
| `ai_smoker3_move2_newtar_interval` | `"1.0"` | 无技能追击时, 检测距离最近的生还者并更换目标的时间间隔 (建议不要小于 0.5 否则会导致Smoker移动卡顿) |
| `ai_smoker3_stop_warn_snd` | `"0"` | 是否停止Smoker准备吐舌时发出的警告音效 |
| `ai_smoker3_action_cover` | `"1"` | 是否使用原生 Actions 子状态机 AnneSmokerCover (ILocomotion::Approach) 替代掩体撤离 BOT_CMD_MOVE |
| `ai_smoker3_plugin_name` | `"ai_smoker3"` | 插件配置参数 |
