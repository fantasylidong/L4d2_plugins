# [ANNE-GP-25] AI Boomer 真人瞬时射线喷吐补丁 (`boomer_human_vomit`)

> **一句话定位**：通过 `SourceScramble` 热补丁 `CVomit::UpdateAbility` 中的 `IsBot()` 分支，使 AI Boomer 改走真人特感的瞬时延迟补偿射线喷吐判定而非原版慢速飞行粒子（**仅支持 Linux 服务端**）。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-25` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/boomer_human_vomit`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | 东 (`anne` / `AnneHappy`) · 原创自研 |
| **编译平台** | **仅 Linux (`Linux x86 SRCDS`)**<br>`依赖 Linux server_srv.so 专属签名与字节校验 \| spcomp64 1.12.0.7263 \| SourceMod >= 1.12` |
| **必需依赖** | `sourcescramble`、配套 `gamedata/l4d2_boomer_human_vomit.txt`（仅含 `linux` 平台签名与字节补丁） |
| **可选联动** | [`ANNE-AI-05` Boomer 智能喷吐 AI](../../ai-spawn/ai_boomer3/README.md) · [`ANNE-GP-24` 特感空中技能补丁](../air_abilities_patch/README.md) · [`ANNE-GP-26` 右键推击与胖子被推延迟](../m2_control_eq/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 Linux `l4d2_boomer_human_vomit.txt`，解压至 `left4dead2/` 即可） | [`ANNE-GP-25-boomer_human_vomit.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-25-boomer_human_vomit.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_boomer_human_vomit.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/boomer_human_vomit/l4d2_boomer_human_vomit.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_boomer_human_vomit.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/boomer_human_vomit/l4d2_boomer_human_vomit.sp) |
| **GameData 签名 (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/`（**仅 Linux `server_srv.so` 符号与偏移**） | [`l4d2_boomer_human_vomit.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_boomer_human_vomit.txt) |

---

## 三、核心原理与平台限制说明

1. **引擎底层机制差异**：
   - 在原版 L4D2 引擎 `CVomit::UpdateAbility` 的每个喷吐 Tick 中，服务端会调用 `CBasePlayer::IsBot()` 进行分支跳转：
     - **AI Bot 分支**：走 `CVomitParticle::Create` 生成慢速飞行呕吐粒子，极易在近身移动、高移速拉扯或跳喷时被生还者轻松侧移躲开。
     - **真人玩家分支**：走带延迟补偿（Lag Compensation）的同帧瞬时射线（Trace）判定并在当帧直接触发 `OnVomitCollide` 上胆汁（无飞行延迟，体验与对抗服真人 Boomer 一致）。
   - 本插件在开启 `l4d2_boomer_human_vomit 1` 时将该 `jne` 跳转指令热替换为 `6` 字节 `NOP (0x90)`，让 AI Boomer 直接落入真人瞬时射线判定分支。
2. **安全降级与热卸载保护**：
   - 启动时自动校验目标偏移处的原始机器码（`\x0F\x85\xD0\x06\x00\x00`）；若遇到游戏大更新导致字节变动或其他插件已改写该位置，插件**不会令服务器崩溃或报错退出**，而是自动记录一条日志并保持原版行为。
   - 修改 ConVar 或卸载插件（`OnPluginEnd`）时自动还原原始机器码。
3. **⚠️ Linux 专属平台说明**：
   - `gamedata/l4d2_boomer_human_vomit.txt` 目前仅提供 Linux `server_srv.so` 符号 `@_ZN6CVomit13UpdateAbilityEv` 及偏移 `162h`，**不支持 Windows SRCDS**（在 Windows 服加载会打印校验失败日志并自动停用补丁）。

---

## 四、安装步骤

1. 确保你的 **Linux L4D2 服务端**已安装 `SourceScramble` 扩展。
2. 下载 [`ANNE-GP-25-boomer_human_vomit.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-25-boomer_human_vomit.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 插件默认以安全关闭状态（`l4d2_boomer_human_vomit 0`）启动；在服务器配置或高难度档位 cfg 中加入 `sm_cvar l4d2_boomer_human_vomit 1` 即可激活。

---

## 五、参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d2_boomer_human_vomit` | `0` | `1` = AI Boomer 启用真人瞬时射线喷吐路径（即刻命中，无飞行粒子）；`0` = 恢复引擎默认粒子喷吐 |
| `sm_boomer_human_vomit_status` | `ADMFLAG_ROOT` | 管理员/服务端控制台诊断指令：实时读取目标内存首尾字节并报告当前处于 `patched (90 90)` 还是 `original` 状态 |
