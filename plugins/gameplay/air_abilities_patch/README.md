# [ANNE-GP-24] 特感空中技能补丁与舌头视线/梯子防护 (`air_abilities_patch`)

> **一句话定位**：提供可热切换的 Anne-Neri 特感（Smoker / Boomer / Charger）空中技能释放内存补丁，同时封堵 Smoker 爬梯出舌与拖人爬梯漏洞，并以多点采样射线拦截隔墙穿模抓人。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-24` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/air_abilities_patch`） |
| **当前版本** | `1.2.0-anne` |
| **作者 / 来源** | 东 (`AnneHappy`) · 双端签名鸣谢 Crasher |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dhooks`、`left4dhooks`、`sourcescramble`、配套 `gamedata/l4d2_air_data.txt` |
| **可选联动** | 自动检测分兵种 AI ConVar：`ai_smoker3_jump_pull`（[`ANNE-AI-07`](../../ai-spawn/ai_smoker3/README.md)）、`ai_BoomerJumpVomit`（[`ANNE-AI-05`](../../ai-spawn/ai_boomer3/README.md)）、`ai_charger3_air_charge`（[`ANNE-AI-04`](../../ai-spawn/ai_charger3/README.md)） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与双端 `l4d2_air_data.txt`，解压至 `left4dead2/` 即可） | [`ANNE-GP-24-air_abilities_patch.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-24-air_abilities_patch.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d_air_abilities_patch.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/air_abilities_patch/l4d_air_abilities_patch.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d_air_abilities_patch.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/air_abilities_patch/l4d_air_abilities_patch.sp) |
| **GameData 签名 (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/`（含 Linux / Windows 内存补丁与签名） | [`l4d2_air_data.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_air_data.txt) |

---

## 三、核心功能与解耦架构说明

1. **Anne-Neri 空中技能内存热补丁（`l4d_air_abilities_patch_neri`）**：
   - 基于 `SourceScramble` 管理 4 处引擎 `FL_ONGROUND` 落地检查补丁：`CVomit::IsAbilityReadyToFire`（Boomer 跳喷）、`CTongue::IsAbilityReadyToFire`（Smoker 跳拉）、`CTongue::OnUpdateAttachedToTargetState`（Smoker 滞空不断舌）与 `CCharge::ActivateAbility`（Charger 空中起冲）。
   - **高度解耦软联动**：默认关闭（`0`），开启后在 `L4D_ActivateAbility_*` 阶段动态查询 `ai_smoker3_jump_pull`、`ai_BoomerJumpVomit`、`ai_charger3_air_charge` 三个独立 AI 插件的开关状态，无需编译期硬绑定任何 AI 插件。
2. **全难度常驻 Smoker 梯子规则封堵**：
   - 通过 `DynamicDetour` 拦截 `CTongue::IsAbilityReadyToFire`：只要 Smoker 处于 `MOVETYPE_LADDER` 梯子状态，一律判定舌头未就绪（修复原版在梯脚仍能出舌以及开启空中补丁后爬梯拉人的问题）。
   - 在 `OnPlayerRunCmd` 中，当 Smoker 舌头伸出（`CTongue::m_tongueState != 0` 或已拉住目标）时清空其水平移动输入与速度；若因挤压意外挂上梯子则立即调用 `L4D_Smoker_ReleaseVictim` 强制松口，彻底杜绝“拉着人爬梯高速拖行”。
3. **抓人瞬间多采样点几何遮挡校验（`L4D_OnGrabWithTongue`）**：
   - 独立于 AI 缓存视野，在舌头命中生还者的瞬间从 Smoker 嘴部向目标的**眼部、胸口、左右双肩（12u 偏移）及头部两侧（8u 偏移）**发射 `CONTENTS_SOLID | CONTENTS_MOVEABLE | CONTENTS_WINDOW` 射线。
   - 自动放行铁丝网/栏杆格栅（排除 `CONTENTS_GRATE`）、空气墙、小尸与掉落武器，既能精准拦截隔实墙穿模黑舌，又不会因细电线杆、低矮栏杆或探头侧身误吞合法抓人。

---

## 四、安装步骤

1. 确保服务器已安装 `DHooks`（SM 1.12 内置）、`left4dhooks` 与 `SourceScramble` 扩展。
2. 下载 [`ANNE-GP-24-air_abilities_patch.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-24-air_abilities_patch.zip)，解压覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/l4d_air_abilities_patch.smx` 与 `gamedata/l4d2_air_data.txt`）。
3. 重启服务器或执行 `sm plugins load l4d_air_abilities_patch`。

---

## 五、核心参数与联动开关（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d_air_abilities_patch_neri` | `0` | 是否启用 Anne-Neri 特感（Smoker / Boomer / Charger）空中释放技能内存补丁（`0` 关闭仅保留梯子与舌头隔墙防护，`1` 开启空中技能支持，支持运行中随时热切换） |
| *(软联动)* `ai_smoker3_jump_pull` | *(由 AI 插件提供)* | 当 `l4d_air_abilities_patch_neri 1` 时，控制 AI Smoker 是否允许离地跳拉 |
| *(软联动)* `ai_BoomerJumpVomit` | *(由 AI 插件提供)* | 当 `l4d_air_abilities_patch_neri 1` 时，控制 AI Boomer 是否允许离地跳喷 |
| *(软联动)* `ai_charger3_air_charge` | *(由 AI 插件提供)* | 当 `l4d_air_abilities_patch_neri 1` 时，控制 AI Charger 是否允许离地空中冲锋 |
