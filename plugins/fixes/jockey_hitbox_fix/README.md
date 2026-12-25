# [ANNE-FIX-23] Jockey 骑乘姿态 Hitbox 偏移修复 (`jockey_hitbox_fix`)

> 一句话定位：消除被骑乘生还者错误残留的蹲伏包围盒标志（`FL_DUCKING`），并根据 8 名一二代生还者各自真实的模型身高缩放系数动态补偿 Jockey 的 `m_flEstIkOffset` 逆运动学高度偏移，彻底解决“Jockey 骑在 Rochelle/Zoey/Coach 头上时准星瞄头开枪却打空穿过”的经典判定顽疾。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-23` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/jockey_hitbox_fix`） |
| **插件文件名** | `l4d2_jockey_hitbox_fix.sp` → `l4d2_jockey_hitbox_fix.smx` |
| **当前版本** | `2.2` |
| **作者 / 来源** | Forgetest · AnneHappy 按需 `PostThink` 钩子生命周期加固版 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `left4dhooks`（用于 `L4D2_GetSurvivorSetMod` 识别一二代角色集） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录） | [`ANNE-FIX-23-jockey_hitbox_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-23-jockey_hitbox_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_jockey_hitbox_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/jockey_hitbox_fix/l4d2_jockey_hitbox_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_jockey_hitbox_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/jockey_hitbox_fix/l4d2_jockey_hitbox_fix.sp) |

## 核心功能与 Anne 增强说明

1. **精准修正不同身高生还者头顶的 Jockey Hitbox**：
   - Source 引擎计算骨骼 Hitbox 世界坐标时叠加了 `m_flEstIkOffset`（`CBaseAnimating::m_flModelScale + 24`）。而 L4D2 各生还者实际身高缩放并不一致（例如 Rochelle/Zoey 为 `0.888`，Ellis 为 `0.955`，Coach 为 `1.05`），导致骑乘在不同角色背上的视觉模型高度与服务端默认 Hitbox 严重错位。
   - 本插件在骑乘期间自动按被骑生还者的真实一二代角色身高比例写入精确的 `HumanHeight * (scale - 1.0)` 偏移，同时剥离受害者身上错误的 `FL_DUCKING` 标志，并在 `jockey_ride_end` 解控时立即将 Jockey 的 `m_flEstIkOffset` 归零。
2. **Anne `2.2` 稀疏挂钩与防叠加保护**：
   - 仅在生还者处于被 Jockey 骑乘期间对其单独挂载 `SDKHook_PostThink`，解控、断线、换图或人机替换（`player_bot_replace` / `bot_player_replace`）时严格追踪 `g_bHooked[client]` 成对摘钩，零闲置帧耗且兼容 `m_survivorCharacter` 越界自定义角色兜底。

## 安装方法

1. 确保服务器已安装 `left4dhooks`。
2. 下载 [`ANNE-FIX-23-jockey_hitbox_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-23-jockey_hitbox_fix.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d2_jockey_hitbox_fix`。

## 核心参数与指令（ConVars & Commands）

> 本插件为纯事件驱动机制修复插件，加载即自动生效，**无额外 ConVar 或控制台指令**。
