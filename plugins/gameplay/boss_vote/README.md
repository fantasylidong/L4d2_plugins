# [ANNE-GP-36] Boss 路程百分比投票修改与管理员强设 (`boss_vote`)

> 一句话定位：允许对抗模式双方玩家在第一回合准备阶段投票开启、禁用或自定义 Tank 与 Witch 刷新路程百分比，并提供管理员强制设定指令。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-36` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/boss_vote`） |
| **当前版本** | `3.2.8` |
| **作者 / 来源** | Spoon, Forgetest, AnneHappy (东) · 社区经典深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `builtinvotes` 扩展、`colors`、`l4d2util` |
| **可选联动** | [`ANNE-GP-37` (`witch_and_tankifier`)](../witch_and_tankifier/README.md) · `readyup`（准备阶段状态判定） · `l4d2_boss_percents`（路程 HUD 百分比同步刷新） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx`、公共头文件 `.inc` 与 8 语种翻译文件，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-36-boss_vote.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-36-boss_vote.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_boss_vote.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/boss_vote/l4d_boss_vote.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d_boss_vote.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/boss_vote/l4d_boss_vote.sp) |
| **公共头文件 (`.inc` Raw)** | 供外部插件监听 `OnUpdateBosses` Forward | [`l4d_boss_vote.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d_boss_vote.inc) |
| **翻译文件 (`translations` Raw)** | 默认英文与简体/繁体/日/韩/西/葡/越语翻译 | [`l4d_boss_vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d_boss_vote.phrases.txt) · [`chi/l4d_boss_vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/l4d_boss_vote.phrases.txt) · [`zho/l4d_boss_vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/zho/l4d_boss_vote.phrases.txt) |

## 核心功能与解耦架构说明

- **准备阶段 Boss 路程民主投票**：对抗模式上半场处于 `ReadyUp` 未开局状态时，生还者与感染者双方玩家可通过 `!voteboss` / `!bossvote` 发起内置原生面板投票（`builtinvotes`），自定义本局 Tank 和 Witch 的精确刷新百分比（`0` 为禁用，`-` 为保持当前值）。
- **Anne 定制防刷多克与权限收敛**：
  - 接入 [`ANNE-GP-37` (`witch_and_tankifier`)](../witch_and_tankifier/README.md) 的 `IsTankSpawnedThisRound()` 与 `GetTankChangeCooldown()` 接口：若本回合已刷出过路程克，或处于改克冷却期，自动拦截二次改克，彻底杜绝一回合误触发双路程 Tank 的漏洞。
  - 普通 `ADMFLAG_KICK` (`c`) 权限管理员使用 `sm_ftank` / `sm_fwitch` 时仅允许在有效路程区间改点，不可直接传入 `0` 禁用 Boss（禁用需更高管理权限或全体投票），防止低阶权限误关 Boss。
- **解耦事件联动**：投票或强设生效后触发全局 Forward `OnUpdateBosses(int iTank, int iWitch)`，并软联动 `l4d2_boss_percents`（`SetTankDisabled` / `SetWitchDisabled` / `UpdateBossPercents`）实时刷新客户端 `!boss` 面板显示；未安装联动插件时自动跳过不报错。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-36-boss_vote.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-36-boss_vote.zip)，解压覆盖到服务端 `left4dead2/` 目录（自动部署 `plugins/`、`translations/` 与 `scripting/include/`）。
2. **手动单文件安装**：
   - 确保服务端已安装 `builtinvotes` 扩展，推荐同装 [`ANNE-GP-37` (`witch_and_tankifier`)](../witch_and_tankifier/README.md)。
   - 将 `l4d_boss_vote.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `l4d_boss_vote.phrases.txt` 及 `chi/` 等语言子目录翻译文件放入 `left4dead2/addons/sourcemod/translations/`。
3. 重启服务器或执行 `sm plugins load l4d_boss_vote`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d_boss_vote` | `"1"` (`0.0 ~ 1.0`) | 是否允许玩家发起 Boss 刷新百分比投票（`1` = 开启，`0` = 关闭） |
| `sm_voteboss <tank> <witch>` | 全体非旁观玩家 | 在上半场准备阶段发起 Tank 与 Witch 路程百分比投票（传 `0` 禁用，传 `-` 不改动该项） |
| `sm_bossvote <tank> <witch>` | 全体非旁观玩家 | `sm_voteboss` 的同义快捷指令 |
| `sm_ftank <percent>` | `ADMFLAG_KICK` (`c`) | 管理员强制修改本局 Tank 刷新路程百分比（受每局单克与冷却保护限制） |
| `sm_fwitch <percent>` | `ADMFLAG_KICK` (`c`) | 管理员强制修改本局 Witch 刷新路程百分比 |
| `OnUpdateBosses(int iTank, int iWitch)` | 全局 Forward (`l4d_boss_vote.inc`) | Boss 路程更新后向其他插件广播最新 Tank / Witch 百分比（`-1` 表示未变更） |
