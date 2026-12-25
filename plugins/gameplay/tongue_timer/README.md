# [ANNE-GP-27] Smoker 秒解/砍舌技能冷却控制 (`tongue_timer`)

> **一句话定位**：修正原版 L4D2 中 Smoker 刚拉住生还者即被队友秒解/砍舌或被 Tank 拍开时仅产生约 `0.5s` 极短技能冷却的问题，支持分别自定义生还者秒解与 Tank 解控后的舌头 CD。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-27` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/tongue_timer`） |
| **当前版本** | `1.3-anne.1` |
| **作者 / 来源** | Sir · 东（Anne 冷却平衡调优 `1.3-anne.1`） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方运行时扩展依赖（仅使用官方 `SDKHooks`） |
| **可选联动** | [`ANNE-AI-07` Smoker 掩体拉扯 AI](../../ai-spawn/ai_smoker3/README.md) · [`ANNE-GP-28` Smoker 拖拽伤害间隔控制](../smoker_drag_interval/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压至 `left4dead2/` 即可） | [`ANNE-GP-27-tongue_timer.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-27-tongue_timer.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_tongue_timer.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tongue_timer/l4d2_tongue_timer.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_tongue_timer.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tongue_timer/l4d2_tongue_timer.sp) |

---

## 三、核心功能与 Anne 平衡说明

1. **修复原版秒解 0.5 秒光速二拉机制**：
   - 原版引擎中，若 Smoker 的舌头刚命中生还者（尚未进入完整绞杀结算）就被近战砍断、队友推开或枪线秒救触发 `tongue_pull_stopped`，Smoker 只会进入约 `0.5` 秒的极短冷却便能立刻再次出舌，在多特高难服或对抗服中极不合理。
   - 本插件在 `tongue_pull_stopped` 下一帧检测 Smoker 技能计时器，若剩余冷却短于 `l4d2_tongue_delay_survivor`（Anne 版默认调优为 **`4.0` 秒**），则强制将其技能计时器延长至设定值。
2. **Tank 拳击/石头打断舌头独立冷却**：
   - 当被 Smoker 拉住的生还者受到 Tank 攻击（拳击或石头命中）而解控时，自动对原 Smoker 施加 `l4d2_tongue_delay_tank`（默认 **`8.0` 秒**）的技能冷却，防止 Tank 拍飞目标后 Smoker 瞬间无缝二次接控。
3. **闲置 / Bot 接管状态无缝追踪**：
   - 监听 `player_bot_replace` 与 `bot_player_replace` 迁移被拉生还者的 `Smoker UserId` 映射，并支持插件中途热加载（Late Load）。

---

## 四、安装步骤

1. 下载 [`ANNE-GP-27-tongue_timer.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-27-tongue_timer.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. 重启服务器或执行 `sm plugins load l4d2_tongue_timer`。

---

## 五、核心参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_tongue_delay_survivor` | `4.0` | 生还者快速救下/砍断刚拉住的舌头时，赋予 Smoker 的最低技能冷却秒数（原版约为 `0.5s`） |
| `l4d2_tongue_delay_tank` | `8.0` | Tank 拳击或石头命中被拉生还者导致快速解控时，赋予 Smoker 的最低技能冷却秒数（原版约为 `0.5s`） |
