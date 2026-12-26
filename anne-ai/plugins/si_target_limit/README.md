# [ANNE-AI-11] 单生还者特感集火与被控数量上限保护 (`si_target_limit`)

> **定位**：限制同一名生还者同时被多少只特感锁定追击，满额目标自动联动刷特器与选靶系统分流仇恨，避免多特模式下单人被十特瞬间蒸发。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-11` |
| **所属分类** | Anne 特感 AI 增强与刷特强协同体系（`anne-ai/plugins/si_target_limit`） |
| **当前版本** | `2.1` |
| **作者 / 来源** | 东 (fantasylidong / morzlee) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-01` · `ANNE-AI-10` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-11-si_target_limit.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-11-si_target_limit.zip) |
| **预编译二进制 (`SI_Target_limit.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`SI_Target_limit.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/si_target_limit/SI_Target_limit.smx) |
| **插件源码 (`SI_Target_limit.sp`)** | 代码审阅或二次开发 | [`SI_Target_limit.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/anne-ai/plugins/si_target_limit/SI_Target_limit.sp) |
| **公共头文件 (`si_target_limit.inc`)** | 供其他插件编译期调用 Native / Forward | [`si_target_limit.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/si_target_limit.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **3.0 有向路网刷特与全局协同层**，可同时驱动 Actions 3.0 状态机特感 AI（`ANNE-AI-03..09`）或纯 SourcePawn 轻量特感总控 [`GP-22` (`hardsi_core_2`)](../../../plugins/gameplay/hardsi_core_2/README.md)。

- **多特分流核心保护（修复旧仓损坏版本）**：本版本为 `CompetitiveWithAnne` 现行 `2.1` 稳定版，彻底修复早期旧仓库中孤立备份的句柄与越界问题。
- **跨插件 Native 联动**：对外暴露 `si_target_limit.inc` 接口，与 `ANNE-AI-01 (infected_control)` 的 `AnneSpawn_NavCandidatesCollectTeamEx` 满员目标排除及 `ANNE-AI-10 (l4d_target_override)` 选靶重定向无缝配合。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-11-si_target_limit.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-11-si_target_limit.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `SI_Target_limit.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load SI_Target_limit`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_targetlimit_status` | *(管理员命令)* | Show per-survivor SI target counts and limits |
| `SI_target_enable` | `"1"` | 是否开启插件 |
| `SI_enable_option` | `"53"` | 控制类特感掩码（1舌头，2Boomer，4猎人，8Spitter，16猴子，32牛，64Tank）。默认53=舌头+猎人+猴子+牛，共用控制类上限。 |
| `SI_target_limit_auto` | `"1"` | 自动上限：已启用控制类职业预算 / 可动生还者 + 1。预算为对应 z_*/inf_* 上限之和，并钳在 l4d_infected_limit 内。 |
| `SI_target_limit_manual` | `"3"` | 服务器不自动情况下手动限制最大目标的值. |
| `SI_target_rushman_scope` | `"1"` | infected_control 检测到跑男时放开上限的范围：0=全体生还者抬到特感总上限（旧行为），1=仅跑男本人放开，其余生还者保持正常上限。 |
