# [ANNE-FIX-24] Ellis 被 Hunter 扑倒起身时长对齐修复 (`ellis_hunter_bandaid_fix`)

> 一句话定位：修复原版 L4D2 中 Ellis 被 Hunter 扑倒解救后的起身动画长达 79 帧（其余生还者均为 64 帧）、导致扮演 Ellis 的玩家硬直时间比其他角色无故多出约 23.4% 的不公平角色差异。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-24` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/ellis_hunter_bandaid_fix`） |
| **插件文件名** | `l4d2_ellis_hunter_bandaid_fix.sp` → `l4d2_ellis_hunter_bandaid_fix.smx` |
| **当前版本** | `1.4` |
| **作者 / 来源** | Sir, Rena · AnneHappy 状态清理与中途人机接管无缝衔接版 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `left4dhooks`（含 `dhooks`；编译含 `l4d2util` 头文件） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录） | [`ANNE-FIX-24-ellis_hunter_bandaid_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-24-ellis_hunter_bandaid_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_ellis_hunter_bandaid_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/ellis_hunter_bandaid_fix/l4d2_ellis_hunter_bandaid_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_ellis_hunter_bandaid_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/ellis_hunter_bandaid_fix/l4d2_ellis_hunter_bandaid_fix.sp) |

## 核心功能与 Anne 增强说明

1. **精确帧率倍率对齐（`79 / 64 = 1.234375x`）**：
   - 在 `pounce_end` 解救事件触发且受害者为存活未倒地的 Ellis 时，挂载 1 秒超时的稀疏 `AnimHookEnable` 捕获起身序列 `625`（`ANIM_ELLIS_HUNTER_GETUP`），随即切换为 `SDKHook_PostThinkPost` 将 `m_flPlaybackRate` 设为 `1.234375`，并在序列结束的当帧立即自动摘除 `PostThinkPost`，使 Ellis 的起身耗时与 Nick / Rochelle / Coach 分毫不差。
2. **Anne `1.4` 完备异常状态与人机接管移交**：
   - **人机接管无缝续接**：若 Ellis 在起身动画播放途中发生玩家闲置或接管 Bot（`player_bot_replace` / `bot_player_replace`），自动清理旧客户端钩子并将 `1.234375x` 加速平滑移交给新接管实体。
   - **二次被控/硬直立即清理**：全面监听倒地、挂边、死亡、切队、`L4D2_OnStagger_Post` 被推/被震硬直，以及再次被 Hunter/Jockey/Charger/Smoker 控住的事件，第一时间摘钩并销毁超时定时器，彻底杜绝钩子泄漏或污染其他动作播放速率。

## 安装方法

1. 确保服务器已安装 `left4dhooks`。
2. 下载 [`ANNE-FIX-24-ellis_hunter_bandaid_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-24-ellis_hunter_bandaid_fix.zip) 解压覆盖至 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d2_ellis_hunter_bandaid_fix`。

## 核心参数与指令（ConVars & Commands）

> 本插件为纯角色动作公平性修复插件，加载即自动生效，**无额外 ConVar 或控制台指令**。
