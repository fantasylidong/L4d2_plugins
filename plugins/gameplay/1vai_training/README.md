# [ANNE-GP-29] 1vAI 单人训练瞬时起身辅助 (`1vai_training`)

> **一句话定位**：专为单人 1vAI 特感练习模式设计的极简零硬直瞬时起身模块——生还者出安全屋后自动跳过被控/撞倒后的漫长起身动画，与单人扣血自动解控插件解耦配合。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-29` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/1vai_training`） |
| **当前版本** | `1.2` |
| **作者 / 来源** | 东 (`fantasylidong` / `AnneHappy`) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |
| **可选联动** | 单人孤胆扣血解控模块（`Alone`）· [`ANNE-GP-28` Smoker 拖拽伤害间隔 (`alonemode 1`)](../smoker_drag_interval/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压至 `left4dead2/` 即可） | [`ANNE-GP-29-1vai_training.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-29-1vai_training.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`1vai.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/1vai_training/1vai.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`1vai.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/1vai_training/1vai.sp) |

---

## 三、核心功能与架构演进（v1.0 → v1.2 解耦说明）

1. **零硬直瞬时起身机制**：
   - 在单人 1vAI 高频特感对抗训练中，即使单人解控插件在生还者被扑/被拉/被撞后立刻处死或弹开特感，原版漫长的起身动画（Getup Animation）仍会让单人生还者在原地罚站数秒而被后续特感连控致死。
   - 本插件在 `SDKHook_PostThinkPost` 阶段将目标生还者的动画周期属性 `m_flCycle` 直接推进至 `1000.0`，使起身硬直在当帧立即完结并恢复移动与射击控制权。
2. **从 `v1.0` 到 `v1.2` 的性能与职责解耦**：
   - 早期 `1.0` 版（`1v1 instand stand up`）通过监听 `player_hurt` 在每次受伤时重复对受害者挂载 `SDKHook_PostThinkPost`，长时间对局会产生大量重复回调叠加。
   - 当前 `1.2` 版改为仅在 `L4D_OnFirstSurvivorLeftSafeArea`（单人生还者首次离开安全区）时精确挂载一次 `PostThinkPost`，并将**扣血惩罚与强制解控逻辑**完全解耦交由独立的单人模式（`Alone`）插件处理，职责单一、零额外开销。
   - **适用注意**：本插件仅应在 **1vAI / 单人训练模式配置**下按需加载（常规多人团队模式若需精细调节起身秒数，请选装 [`ANNE-GP-04` 被控起身时长控制](../getup_time_control/README.md)）。

---

## 四、安装步骤

1. 确保服务器已安装 `left4dhooks`。
2. 下载 [`ANNE-GP-29-1vai_training.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-29-1vai_training.zip)，解压至服务端 `left4dead2/`（建议在单人 1vAI 模式专属 cfg 中按需 `sm plugins load 1vai`，退出单人模式时 `sm plugins unload 1vai`）。

---

## 五、参数与指令（ConVars & Commands）

本插件为纯事件驱动极简辅助模块，**无额外 ConVar 或控制台指令**，加载即在每局首名生还者出安全屋时自动生效。
