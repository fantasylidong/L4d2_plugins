# [ANNE-FIX-13] 安全门防频繁开关与三方图起点门精确倒塌保护 (`safe_door_spam`)

> 一句话定位：控制起点安全门首次打开后保持常开或直接物理破拆倒地，并为终点安全门施加开关冷却防止恶意连续开关门卡队友；Anne `1.21.1` 版接入 `anne_checkpoint_door` 双重几何/路网校验，彻底杜绝无起点门三方图的终点安全门在开局或触碰时被误判推倒。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-13` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/safe_door_spam`） |
| **插件文件名** | `l4d_safe_door_spam.sp` → `l4d_safe_door_spam.smx` |
| **当前版本** | `1.21.1` |
| **作者 / 来源** | SilverShot · `morzlee` (`AnneHappy`) 三方图终点门防误拆增强 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `left4dhooks`（`>= 1.101`，含 `dhooks`） |
| **多语言翻译** | `translations/{.,chi,zho,es,hu,jp,ko,ru,vi}/safe_door_spam.phrases.txt`（共 9 语言） |
| **配置文件** | 自动生成 `cfg/sourcemod/l4d_safe_spam.cfg` |
| **关联推荐** | [`ANNE-FIX-12` 安全门加载等待锁 (`door_lock`)](../door_lock/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 9 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-FIX-13-safe_door_spam.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-13-safe_door_spam.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d_safe_door_spam.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/safe_door_spam/l4d_safe_door_spam.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d_safe_door_spam.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/safe_door_spam/l4d_safe_door_spam.sp) |
| **中文翻译 (`.phrases.txt` Raw)** | 简体中文翻译文件（`addons/sourcemod/translations/chi/`） | [`chi/safe_door_spam.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/safe_door_spam.phrases.txt) |

## 核心功能与 Anne 增强说明

1. **起点门破拆倒地 & 终点门防恶意玩门**：
   - **起点安全门（First Door）**：支持首次打开后自动保持常开（`1`）或伴随物理音效直接倒塌并在数秒后冻结物理碰撞（`2`，默认），彻底消除玩家堵起点门或反复开关制造噪音刷屏。
   - **终点安全门（Last Door）**：支持设置开门后与关门后的冷却锁定秒数（`l4d_safe_spam_time_open` / `l4d_safe_spam_time_close`），防止个别玩家在关底安全屋门口疯狂开关门害死门外队友。
2. **Anne `1.21.1` 三方图防误拆终点门核心修复**：
   - 原版插件直接信任 `L4D_GetCheckpointFirst()`；在没有起点安全门的三方图（户外/飞机坠毁/天台开局，全图仅关底有一扇 `prop_door_rotating_checkpoint`）上，原版会把**关底终点安全门**当成起点门，一旦玩家跑到终点开门（或触发定时自动倒门），终点安全门直接轰然倒塌报废，导致全队永远无法关门结算过关！
   - Anne `1.21.1` 接入 `anne_checkpoint_door.inc`，对候选门执行 6 探针 OBB 空间检测（排查 `info_changelevel` / `trigger_changelevel` 邻近度、`NAV_SPAWN_PLAYER_START` 出生属性及地图 Flow 比例），一旦确认该门并非真正的起点门，立即放弃起点倒门接管并将其正确归类为终点门保护。

## 安装方法

1. 确保服务器已安装 `left4dhooks`。
2. 下载 [`ANNE-FIX-13-safe_door_spam.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-13-safe_door_spam.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d_safe_door_spam`，按需编辑 `cfg/sourcemod/l4d_safe_spam.cfg`。

## 核心参数与指令（ConVars & Commands）

### ConVars

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d_safe_spam_allow` | `1` | 插件总开关（`0`=关闭，`1`=启用） |
| `l4d_safe_spam_modes` / `l4d_safe_spam_modes_off` | `""` / `""` | 模式白名单 / 黑名单（逗号分隔无空格，留空不限制） |
| `l4d_safe_spam_modes_tog` | `0` | 模式位掩码（`0`=全部，`1`=战役，`2`=生还者，`4`=对抗，`8`=清道夫） |
| `l4d_safe_spam_open` | `2` | 起点安全门开启后行为：`0`=不干预，`1`=保持常开不可再关，`2`=门直接脱落倒地 |
| `l4d_safe_spam_physics` | `3.0` | 倒地安全门保留物理碰撞模拟的秒数（到期后冻结避免卡位，`0.0`=永久保留物理） |
| `l4d_safe_spam_fall_time` | `0.0` | 回合开始（或解锁）多少秒后令起点安全门自动倒塌（`0.0`=不自动倒塌） |
| `l4d_safe_spam_lock` / `l4d_safe_spam_lock_2` | `0.0` / `0.0` | 首回合 / 第二回合起开局锁定起点安全门的秒数（若同时使用 `ANNE-FIX-12` 建议保持 `0.0`） |
| `l4d_safe_spam_touch` / `l4d_safe_spam_touch_2` | `0.0` / `0.0` | 首次尝试推门后延迟多少秒解锁起点门 |
| `l4d_safe_spam_last` | `0` | 回合开始时终点安全门初始状态：`0`=地图默认，`1`=强制关闭，`2`=强制打开 |
| `l4d_safe_spam_type` | `3` | 终点安全门防频繁开关冷却作用时机：`0`=关闭，`1`=仅开门后，`2`=仅关门后，`3`=开/关均生效 |
| `l4d_safe_spam_time_open` | `0.0` | 终点安全门被打开后禁止立刻关上的冷却秒数（如设为 `2.0` 防玩门） |
| `l4d_safe_spam_time_close` | `0.0` | 终点安全门被关上后禁止立刻重开的冷却秒数 |
| `l4d_safe_spam_hint` | `0` | 聊天提示开关：`0`=不提示，`1`=提示谁开关了终点门，`2`=同时提示起点门自动开启 |
| `l4d_safe_spam_skin` | `0` | 安全门外观皮肤替换（仅 L4D2：`0`=地图默认，`1`=经典铁门，`2`=Last Stand 款式） |

### 管理员测试指令

| 指令 | 权限要求 | 说明 |
| --- | --- | --- |
| `sm_door_drop` | `ADMFLAG_ROOT` (`z`) | 使准星指向的安全门立即执行破拆倒地效果（调试测试用） |
| `sm_door_fall` | `ADMFLAG_ROOT` (`z`) | 使当前锁定的起点安全门立即倒塌 |
