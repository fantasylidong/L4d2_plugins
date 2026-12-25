# [ANNE-FIX-02] AI 特感空爆与冲锋减伤修复 (`ai_damage_fix`)

> 一句话定位：修复原版引擎中 AI Hunter 飞扑无法像真人 Hunter 一样被空爆（Skeet）打断、以及 AI Charger 冲锋期间自带 66.7% 巨额减伤的不一致机制；Linux 下采用 `SourceScramble` 0-CPU 原地字节补丁，无补丁环境自动无缝回退至按需 `SDKHook_OnTakeDamage`。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-02` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/ai_damage_fix`） |
| **插件文件名** | `l4d2_ai_damagefix.sp` → `l4d2_ai_damagefix.smx` |
| **当前版本** | `2.0.0` |
| **作者 / 来源** | Tabun, dcx2 · AnneHappy 深度重构（`SourceScramble` 0-CPU 补丁化） |
| **编译平台** | **跨平台 (`Linux / Windows`)** · Linux 启用 `SourceScramble` 内存补丁加速，Windows / 无扩展自动回退纯 SP `SDKHooks` \| `spcomp64 1.12.0.7263` |
| **必需依赖** | SourceMod 内置 `sdktools`、`sdkhooks` |
| **可选加速依赖** | `sourcescramble` 扩展 + [`gamedata/l4d2_ai_damagefix.txt`](../../../gamedata/l4d2_ai_damagefix.txt)（Linux `server_srv.so` 零开销主路径） |
| **关联插件** | [`ANNE-FIX-22` Hunter 飞扑机制内存补丁](../hunter_patch/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata/l4d2_ai_damagefix.txt`，解压至 `left4dead2/`） | [`ANNE-FIX-02-ai_damage_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-02-ai_damage_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_ai_damagefix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/ai_damage_fix/l4d2_ai_damagefix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_ai_damagefix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/ai_damage_fix/l4d2_ai_damagefix.sp) |
| **配套 GameData (`.txt` Raw)** | Linux `SourceScramble` 补丁签名（放入 `addons/sourcemod/gamedata/`） | [`l4d2_ai_damagefix.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ai_damagefix.txt) |

## 核心功能与 Anne 增强说明

1. **统一 AI 特感与真人特感受伤规则**：
   - **AI Hunter 空中空爆（Skeet）修复**：原版 `CTerrorPlayer::OnTakeDamageInternal` 在检测到 `MyNextBotPointer() != NULL` 时直接跳过了 `z_pounce_damage_interrupt`（默认 150 伤害）空中空爆判定。修补后 AI Hunter 在飞扑途中累计受到达到阈值的伤害即可像真人 Hunter 一样被干净空爆秒杀。
   - **AI Charger 冲锋减伤移除（Level 修复）**：原版 `Charger::OnTakeDamage`（仅绑定在 `_ZTV7Charger` AI 虚表）在 `IsCustomAbilityActive()` 期间将所受伤害乘以 `0.333f`（仅受 1/3 伤害），导致近战一刀秒牛（Level）或集火秒冲锋 AI 牛失效。修补后跳过该 `0.333f` 缩放，恢复与真人 Charger 完全一致的 1:1 受伤倍率（注：早期 1.x 版本基于 `SDKHooks` 编写的 Spitter 被推硬直无伤补偿已在现代引擎/Anne 环境中收敛，2.0.0 专注于无损收编上述两项核心特感受伤机制）。
2. **Anne `2.0.0` 双轨零开销架构**：
   - **Linux 0-CPU 主路径**：当安装了 `SourceScramble` 且 `l4d2_ai_damagefix.txt` 字节校验通过时，直接应用 `AIHunter::PounceInterrupt`（`NOP` 跳过 AI 分支）与 `AICharger::SkipChargeDamageReduction`（`je → jmp` 跳过 `0.333f` 乘法），**不注册任何游戏事件与 `OnTakeDamage` 钩子，运行时 CPU 开销严格为 0**。
   - **Windows / 无扩展自动降级回退**：若未安装 `SourceScramble` 或运行在 Windows 服务端，插件不会报错停机，而是自动按位启用稀疏事件驱动的 `SDKHook_OnTakeDamage`（仅挂载当前存活的 AI Hunter / AI Charger 实体，死亡或换队立即摘钩）。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-FIX-02-ai_damage_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-02-ai_damage_fix.zip)，解压覆盖到服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 将 [`l4d2_ai_damagefix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/ai_damage_fix/l4d2_ai_damagefix.smx) 放入 `addons/sourcemod/plugins/`；
   - （Linux 推荐）安装 `SourceScramble` 扩展并将 [`l4d2_ai_damagefix.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ai_damagefix.txt) 放入 `addons/sourcemod/gamedata/`。
3. 重启服务器或执行 `sm plugins load l4d2_ai_damagefix`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `sm_aidmgfix_enable` | `3` | 功能位掩码开关（可相加组合，支持运行时动态热切换内存补丁）：<br>• `0` = 全部关闭<br>• `1` = 启用 AI Hunter 飞扑空爆（Skeet）伤害打断<br>• `2` = 移除 AI Charger 冲锋 1/3 减伤限制<br>• `3` = 同时开启以上两项修复 |
