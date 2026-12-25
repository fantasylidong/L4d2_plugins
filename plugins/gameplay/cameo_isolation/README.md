# [ANNE-GP-44] 短暂时刻一代客串演出与生还者跨代角色隔离保护 (`cameo_isolation`)

> 一句话定位：在开放八人跨代角色（允许玩家扮演 Bill / Zoey / Louis / Francis）的服务器上，精准隔离《短暂时刻》等地图的一代 NPC 守护者演出（Team 4）与生还者玩家（Team 2），既完整保留桥上火力支援演出，又防止生还者被剧情脚本强行抓走定身摆造型。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-44` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/cameo_isolation`） |
| **当前版本** | `1.0.4` |
| **作者 / 来源** | Easy, DeepSeek, AnneHappy (东) · 原创自研跨代保护补丁 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、配套 [`gamedata/l4d2_cameo_isolation.txt`](../../../gamedata/l4d2_cameo_isolation.txt) |
| **可选联动** | [`ANNE-GP-41` (`survivor_identity_select`)](../survivor_identity_select/README.md) · [`ANNE-GP-42` (`survivor_identity_manager`)](../survivor_identity_manager/README.md) · [`ANNE-GP-45` (`survivor_slot_mirror`)](../survivor_slot_mirror/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx` 与双端 `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-44-cameo_isolation.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-44-cameo_isolation.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_cameo_isolation.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/cameo_isolation/l4d2_cameo_isolation.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_cameo_isolation.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/cameo_isolation/l4d2_cameo_isolation.sp) |
| **配套签名 (`gamedata` Raw)** | Linux / Windows 双端 `CL4D1SurvivorSpawn::InputSpawnSurvivor` 等三处拦截签名 | [`l4d2_cameo_isolation.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_cameo_isolation.txt) |

## 核心功能与解耦架构说明

- **问题根源剖析**：
  - 在《短暂时刻》（`c6m1_riverbank`、`c6m3_port`）及部分带一代客串演出的三方图中，地图实体通过 `!zoey` / `!louis` / `!francis` 过程式选择器调用引擎 `GetCharacterFromName -> CTerrorPlayer::GetPlayerByCharacter` 查找角色并把目标拉到阳台上锁死控制权（`EnableControl(false)`）播放固定站桩演出。
  - 当服务器通过 [`ANNE-GP-41`](../survivor_identity_select/README.md) 或多人扩容让生还者队伍（Team 2）中有人扮演一代角色时，引擎会误把正在闯关的真人/生还 Bot 抓到高台锁死成木头人，甚至按下电梯按钮二次触发传送导致卡关。
- **三点无超时精准拦截（保留 Team 4 客串演出，100% 豁免 Team 2 生还者）**：
  1. `CL4D1SurvivorSpawn::InputSpawnSurvivor`：允许正常生成 Team 4 守护者 NPC Bot，仅拦截其内部顺带抓走场上同角色生还者的 `Teleport` 调用。
  2. `CTerrorPlayer::SetPlayerPositionEntity`：识别客串站位点（`targetname` 含 `zoey` / `louis` / `francis` / `bill`），对 Team 2 生还者直接跳过位置绑定与按键锁定，对 Team 4 守护者原样放行。
  3. `CTerrorPlayer::InputTeleportToSurvivorPosition`：拦截面向生还者阵营的客串机位传送与僵直动作序列（`SetCustomSequence`），且判定不依赖时间窗口，彻底防御电梯启动等中后期二次脚本重绑。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-44-cameo_isolation.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-44-cameo_isolation.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 将 `l4d2_cameo_isolation.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `l4d2_cameo_isolation.txt` 放入 `left4dead2/addons/sourcemod/gamedata/`。
3. 重启服务器或执行 `sm plugins load l4d2_cameo_isolation`。

## 核心参数与指令（ConVars）

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_cameo_enable` | `"1"` (`0 ~ 1`) | 一代客串演出与生还者队伍隔离保护总开关（`1` = 开启，`0` = 关闭） |
| `l4d2_cameo_clean_unnamed_positions` | `"0"` (`0 ~ 1`) | 是否在非终局客串地图上单次清理未命名的起始 `info_survivor_position` 实体（默认 `0` 不清理） |
| `l4d2_cameo_debug` | `"0"` (`0 ~ 1`) | 是否输出地图客串模式检测与三次拦截点命中调试日志 |
