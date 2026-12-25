# [ANNE-GP-38] 对抗模式 Tank 控制权公平轮换与分配系统 (`tank_control_eq`)

> 一句话定位：在感染者队伍成员之间公平轮换分配 Tank 控制权，支持断线宽限期找回、管理员洗牌/指派以及向其他插件广播接克事件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-38` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/tank_control_eq`） |
| **当前版本** | `0.0.30` |
| **作者 / 来源** | arti, Sheo, Sir, Altair-Sossai, AnneHappy (东) · Competitive-Rework 适配增强 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、`readyup`、`colors` |
| **可选联动** | [`ANNE-AI-01` (`infected_control`)](../../ai-spawn/infected_control/README.md) · [`ANNE-GP-36` (`boss_vote`)](../boss_vote/README.md) · [`ANNE-GP-37` (`witch_and_tankifier`)](../witch_and_tankifier/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx`、`l4d_tank_control_eq.inc` 与 8 语种翻译文件，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-38-tank_control_eq.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-38-tank_control_eq.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_tank_control_eq.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_control_eq/l4d_tank_control_eq.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d_tank_control_eq.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_control_eq/l4d_tank_control_eq.sp) |
| **公共头文件 (`.inc` Raw)** | 供让克/面板插件读取 `GetTankSelection` 及监听接克 Forward | [`l4d_tank_control_eq.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d_tank_control_eq.inc) |
| **翻译文件 (`translations` Raw)** | 默认英文与简体/繁体/日/韩/西/葡/越语翻译 | [`l4d_tank_control_eq.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d_tank_control_eq.phrases.txt) · [`chi/l4d_tank_control_eq.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/l4d_tank_control_eq.phrases.txt) · [`zho/l4d_tank_control_eq.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/zho/l4d_tank_control_eq.phrases.txt) |

## 核心功能与解耦架构说明

- **团队无重样公平轮换池**：按 SteamID 记录本场战役中已担任过 Tank 的特感玩家队列；每回合优先从未拿过克的特感真玩家中随机抽取当轮控克人，全员轮完一轮后自动重置，避免引擎原生随机导致单人连拿或整场无缘控克。
- **断线重连宽限窗口与怒气继承**：通过 `tankcontrol_force_window` 支持原定控克玩家短暂掉线重连后取回控克资格，并记录断线时的怒气值（Frustration），防止恶意拔线刷满二克怒气。
- **Anne 性能优化与刷特软联动**：
  - 优化外围 Hook 生命周期，仅在需要阶段挂载回调，避免空转开销。
  - 通过 `#undef REQUIRE_PLUGIN` 软联动 `infected_control`，在混合对抗/多特环境下兼容 AI 与真人特感并存时的控克候选筛选。
- **标准化对外接口**：暴露 `GetTankSelection()` Native 以及 `TankControl_OnTankSelection`、`TankControl_OnTryOfferingTankBot` 两个全局 Forward，供让克（`tankswap`）、计分与解说面板无缝订阅。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-38-tank_control_eq.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-38-tank_control_eq.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 确保已安装 `left4dhooks` 与 `readyup`。
   - 将 `l4d_tank_control_eq.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `l4d_tank_control_eq.phrases.txt` 及 `chi/` 等各语种目录放入 `left4dead2/addons/sourcemod/translations/`。
3. 重启服务器或执行 `sm plugins load l4d_tank_control_eq`。

## 核心参数与指令（ConVars, Commands & Natives）

| 参数 / 指令 / 接口 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `tankcontrol_print_all` | `"0"` | 谁可以看到本回合即将接管 Tank 的玩家播报（`0` = 仅感染者阵营可见，`1` = 全服所有人可见） |
| `tankcontrol_force_window` | `"0.0"` | 原定控克玩家掉线/切走后在多少秒内回到特感队仍可重新拿回控克权（`0.0` = 关闭） |
| `tankcontrol_debug` | `"0"` | 是否向控制台输出控克候选池抽取与接管调试信息 |
| `sm_tank` / `sm_boss` / `sm_witch` | 全体或感染者玩家 | 查看当前回合排定的 Tank 控制人选（可见范围受 `tankcontrol_print_all` 控制） |
| `sm_tankshuffle` | `ADMFLAG_SLAY` (`f`) | 管理员重新在当前特感队内随机洗牌抽取一名控克玩家 |
| `sm_givetank <#userid\|name>` | `ADMFLAG_SLAY` (`f`) | 管理员手动指定某名感染者玩家接管本回合的下一只 Tank |
| `GetTankSelection()` | Public Native (`l4d_tank_control_eq.inc`) | 返回当前排定接克特感玩家的客户端索引（无有效候选时返回 `-1`） |
