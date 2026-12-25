# [ANNE-GP-33] 对抗引擎单回合推进战役化模式 (`versus_coop_mode`)

> **一句话定位**：在保持底层 `mp_gamemode=versus`（支持真人玩家随时加入特感阵营当“内鬼”）的前提下，屏蔽对抗模式下半场换边、全屏计分板与对抗实体过滤，实现与合作战役一致的**单回合过关直接进下一章**体验。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-33` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/versus_coop_mode`） |
| **当前版本** | `1.0.4-anne1` |
| **作者 / 来源** | sorallll · 东（Anne 新增 `VersusCoopMode_IsMapTransitioning` 换关状态 Native 联动） |
| **编译平台** | 跨平台（`Linux / Windows` 含 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`）*（注：`versus_coop_mode.txt` 内存补丁与函数签名含双端，但 `m_bIsFirstRoundFinished` / `m_bIsSecondRoundFinished` 偏移当前仅维护了 Linux 值，Windows 服需补齐该两项偏移）* |
| **必需依赖** | `dhooks`、`left4dhooks`、`sourcescramble`、配套 `gamedata/versus_coop_mode.txt` |
| **可选联动** | [`ANNE-GP-32` 纯战役三方图对抗机关兼容层](../coop_versus_compat/README.md) · [`ANNE-GP-35` 随机混合地图组 (`mixmap`)](../mixmap/README.md)（自动调用 `VersusCoopMode_IsMapTransitioning` 同步切图时机） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `versus_coop_mode.txt`，解压至 `left4dead2/` 即可） | [`ANNE-GP-33-versus_coop_mode.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-33-versus_coop_mode.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`versus_coop_mode.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/versus_coop_mode/versus_coop_mode.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`versus_coop_mode.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/versus_coop_mode/versus_coop_mode.sp) |
| **GameData 签名 (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/` | [`versus_coop_mode.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/versus_coop_mode.txt) |

---

## 三、核心功能与 Anne 扩展说明

1. **为什么需要 `versus_coop_mode`（现代内鬼多特服底座）**：
   - 在纯 `coop` 引擎模式下强行塞入真人特感玩家会受到引擎诸多幽灵态 UI、复活与计分板限制；而直接开原生 `versus` 又会导致每关必须打上下两个半场、强行交换队伍以及移除合作模式专属实体。
   - 本插件通过对底层引擎打入 3 处 `SourceScramble` 内存补丁（`CDirector::Restart`、`CDirectorVersusMode::RestartVersusLevelOnVote`、`CleanUpMap::ShouldCreateEntity`）并 Detour `CDirectorVersusMode::RestartVsMode`：
     - **生还者进安全屋过关**：直接触发章节切换进入下一关，不打第二半场、不交换生还/特感队伍。
     - **生还者团灭**：像合作战役一样直接重开当前章节，而不是进入下半场换边。
     - **拦截 `fullscreen_vs_scoreboard` VGUI 消息**：隐藏对抗半场结算全屏弹窗，还原纯粹战役沉浸感。
2. **Anne `1.0.4-anne1` 换关状态 Native 扩展**：
   - 注册插件库 `"versus_coop_mode"` 并暴露 `native bool VersusCoopMode_IsMapTransitioning();`：当 `Event_MapTransition` 经过 `ZombieManager::OnChangelevelStart` 校验确认为合法过关切图时返回 `true`，被拦截时返回 `false`，使 [`ANNE-GP-35` (`l4d2_mixmap`)](../mixmap/README.md) 等换图调度插件能够精确区分真实过关与伪事件。

---

## 四、安装步骤

1. 确保服务器已安装 `DHooks`、`left4dhooks` 与 `SourceScramble`。
2. 下载 [`ANNE-GP-33-versus_coop_mode.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-33-versus_coop_mode.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 在需要将 `mp_gamemode "versus"` 改造为单回合推进合作/内鬼模式的模式配置中执行 `sm plugins load versus_coop_mode`（切回标准竞技对抗模式时请卸载本插件）。

---

## 五、参数与对外接口（ConVars & Natives）

| 名称 | 默认值 / 原型 | 说明 |
| --- | --- | --- |
| `versus_coop_mode_version` | `1.0.4-anne1` | 插件版本号只读标识 ConVar（`FCVAR_DONTRECORD`，已移除 `FCVAR_NOTIFY` 避免污染 `A2S_RULES` 刷服包） |
| `VersusCoopMode_IsMapTransitioning` | `native bool VersusCoopMode_IsMapTransitioning();` | 返回当前回合是否已通过校验并正在执行有效章节过关换图 |
