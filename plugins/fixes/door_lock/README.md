# [ANNE-FIX-12] 安全门加载等待锁与三方图终点门防误锁修复 (`door_lock`)

> 一句话定位：在章节过关换图后自动锁定起点安全门（并仅冻结生还者 Bot，真人接管立解），等待所有连接中的玩家加载完毕或准备就绪后再开门；Anne `2.14` 版引入 `anne_checkpoint_door` 路网与换图触发器几何校验，彻底攻克“无起点门三方图把终点安全门误判锁死导致全队无法进门过关”的致命缺陷。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-12` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/door_lock`） |
| **插件文件名** | `l4d2_door_lock.sp` → `l4d2_door_lock.smx` |
| **当前版本** | `2.14` |
| **作者 / 来源** | alasfourom · `morzlee` (`AnneHappy`) 深度重构（三方图门判定/Bot 独立冻结/跨图句柄安全） |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |
| **多语言翻译** | `translations/{.,chi,zho,jp,ko,vi}/l4d2_door_lock.phrases.txt`（共 6 语言） |
| **配置文件** | 自动生成 `cfg/sourcemod/l4d2_door_lock.cfg` |
| **关联推荐** | [`ANNE-FIX-13` 安全门防频繁开关与三方图起点门倒塌保护 (`safe_door_spam`)](../safe_door_spam/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 6 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-FIX-12-door_lock.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-12-door_lock.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_door_lock.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/door_lock/l4d2_door_lock.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_door_lock.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/door_lock/l4d2_door_lock.sp) |
| **中文翻译 (`.phrases.txt` Raw)** | 简体中文翻译文件（`addons/sourcemod/translations/chi/`） | [`chi/l4d2_door_lock.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/l4d2_door_lock.phrases.txt) |

## 核心功能与 Anne 增强说明

1. **Anne `2.14` 三方图起点门 vs 终点门精确几何/路网鉴别（`anne_checkpoint_door.inc`）**：
   - 在许多开放式起点（无起点安全屋门，全图只有一扇终点安全门）或 Nav Flow 异常的三方图上，`L4D_GetCheckpointFirst()` 会直接把**终点安全门**当成第一扇安全门返回！传统锁门插件一旦将其锁死，生还者千辛万苦跑到关底却打不开终点安全门直接卡死。
   - 本插件在门实体局部包围盒（OBB）周围生成 6 个三维探测点：若接触或紧邻 `info_changelevel` / `trigger_changelevel`（32 单位内），或所在 Nav Area 既无 `NAV_SPAWN_PLAYER_START` 属性又处于地图后半程 Flow（`>= 50%` 或 `>= 2000` 距离），立即拒绝将其作为起点门上锁！
2. **仅冻结生还者 AI Bot，真人接管自动解冻（`l4d2_doorlock_freeze_survivor_bots 1`）**：
   - 替代过去粗暴修改全局 `nb_player_stop 1` 导致特感/Witch 一并呆滞的做法，锁门期与首关真人出门前仅精准冻结未被接管的生还者 Bot，防止机械硬盘慢载玩家还没进服就被 AI Bot 抢先开门触发尸潮。
3. **防频繁重触发 `OnFirstSurvivorLeftSafeArea` 与跨图定时器零泄漏**：
   - 推迟越界 Bot 拉回时机直至安全区钩子走完，彻底修复与 Confogl / 计分插件联动时重复触发离开安全屋回调的 Bug；换图时严格清理 `TIMER_FLAG_NO_MAPCHANGE` 句柄并打印清晰的门未解锁原因提示（带 5 秒防刷屏冷却）。

## 安装方法

1. 确保服务器已安装 `left4dhooks`。
2. 下载 [`ANNE-FIX-12-door_lock.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-12-door_lock.zip)，解压覆盖至 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d2_door_lock`，按需调整 `cfg/sourcemod/l4d2_door_lock.cfg`。

## 核心参数与指令（ConVars & Commands）

### ConVars

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_doorlock_plugin_enable` | `1` | 插件总开关（`1`=启用，`0`=关闭） |
| `l4d2_doorlock_game_mode` | `"versus,coop"` | 启用锁门的游戏模式列表（英文逗号分隔无空格，留空代表全模式启用） |
| `l4d2_doorlock_loaders_time` | `40` | 过关换图后最多等待仍在加载中的玩家多少秒 |
| `l4d2_doorlock_countdown` | `0` | 全员加载完成后解锁安全门前的额外倒计时秒数 |
| `l4d2_doorlock_freeze_survivor_bots` | `1` | `1`=锁门期及首关真人离开前仅冻结生还者 Bot（真人接管自动解冻）；`0`=使用旧式全局 `nb_player_stop` |
| `l4d2_doorlock_glow_enable` | `1` | 是否为起点安全门启用锁门/解锁状态轮廓发光提示 |
| `l4d2_doorlock_glow_range` | `500` | 安全门状态轮廓发光可见距离 |
| `l4d2_doorlock_lock_glow_color` | `"255 0 0"` | 锁定状态下的门发光 RGB 颜色（默认红色） |
| `l4d2_doorlock_unlock_glow_color` | `"0 255 0"` | 解锁状态下的门发光 RGB 颜色（默认绿色） |
| `l4d2_doorlock_enable_ready_mode` | `0` | 是否启用内置面板准备就绪模式（服务器已有独立 `ReadyUp` 插件时请保持 `0`） |
| `l4d2_doorlock_readyup_time` | `120` | 内置准备模式最长等待强制开局秒数 |
| `l4d2_doorlock_readyup_percent` | `75.0` | 内置准备模式触发开局所需的最低准备人数百分比 |
| `l4d2_doorlock_unready_counts` | `2` | 内置准备模式每回合允许玩家取消准备（`!unready`）的次数上限 |
| `l4d2_doorlock_readyup_notify` | `1` | 团队准备就绪时是否发送聊天框通知 |
| `l4d2_doorlock_leavers_notify` | `2` | 锁门期强行溜出安全屋被传回时的提示方式（`0`=无，`1`=聊天框，`2`=屏幕中心提示） |
| `l4d2_doorlock_add_commands` | `"!map,!buy,!shop"` | 防止打断内置准备面板的聊天指令白名单 |

### 指令

| 指令 | 权限要求 | 说明 |
| --- | --- | --- |
| `sm_lock` / `sm_unlock` | `ADMFLAG_GENERIC` (`b`) | 管理员手动强制锁定 / 强制解锁当前起点安全门 |
| `sm_ready` / `sm_unready` | 所有玩家 | 当开启 `l4d2_doorlock_enable_ready_mode 1` 时切换个人准备/未准备状态 |
