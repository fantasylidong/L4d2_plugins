# [ANNE-GP-45] 一代地图脚本选择器跨代生还者槽位镜像传送 (`survivor_slot_mirror`)

> 一句话定位：解决一代地图及一代风格三方图仅通过 `!bill` / `!zoey` / `!louis` / `!francis` 脚本选择器传送全队进入过场或救援区域时，扮演二代角色（Nick / Rochelle / Coach / Ellis）的玩家被遗留在原地无法过关的痛点。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-45` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/survivor_slot_mirror`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | Easy, DeepSeek, AnneHappy (东) · 原创自研跨代地图兼容补丁 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、配套 [`gamedata/l4d2_survivor_slot_mirror.txt`](../../../gamedata/l4d2_survivor_slot_mirror.txt) |
| **可选联动** | [`ANNE-GP-42` (`l4d2_survivor_set_manager`)](../survivor_identity_manager/README.md) · [`ANNE-GP-41` (`survivor_identity_select`)](../survivor_identity_select/README.md) · [`ANNE-GP-44` (`cameo_isolation`)](../cameo_isolation/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx` 与双端 `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-45-survivor_slot_mirror.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-45-survivor_slot_mirror.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_survivor_slot_mirror.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_slot_mirror/l4d2_survivor_slot_mirror.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_survivor_slot_mirror.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_slot_mirror/l4d2_survivor_slot_mirror.sp) |
| **配套签名 (`gamedata` Raw)** | Linux / Windows 双端 `CTerrorPlayer::InputTeleportToSurvivorPosition` 与 `GetPlayerByCharacter` 签名 | [`l4d2_survivor_slot_mirror.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_survivor_slot_mirror.txt) |

## 核心功能与解耦架构说明

- **为什么一代地图开启八人角色池后会卡关**：
  - 众多基于一代架构制作的三方战役图在触发坠落过场、直升机登机或终局集体进场时，地图实体逻辑只向 `!bill`（4）、`!zoey`（5）、`!francis`（6）、`!louis`（7）四个选择器发送 `TeleportToSurvivorPosition`。
  - 当服务器通过 [`ANNE-GP-42` (`l4d2_survivor_set_manager`)](../survivor_identity_manager/README.md) 在一代图开放了二代生还者角色（`0:Nick 1:Rochelle 2:Coach 3:Ellis`），或队伍完全由混搭角色组成时，二代角色永远收不到该实体输入，被孤零零留在空气墙外导致整局卡死。
- **槽位镜像配对 + 批次末尾全员兜底补传**：
  1. **原生一代图精准激活**：仅在任务原始 `survivor_set == 1` 的一代地图上自动启用，绝不误触二代地图的正常客串脚本。
  2. **落点反查与 `0↔4 / 1↔5 / 2↔6 / 3↔7` 镜像输入**：监听 `InputTeleportToSurvivorPosition` Post 回调，根据落点坐标在 `128.0` 半径内反查对应的 `info_survivor_position` 机位名称；一旦确认地图正在批量转移小队（≥2 名生还者被移位），立即按 `Nick↔Bill`、`Rochelle↔Zoey`、`Coach↔Francis`、`Ellis↔Louis` 槽位映射，向配对的另一代角色注入**完全相同的 `TeleportToSurvivorPosition` 输入**，使镜头锁定与过场姿态与原生毫无二致。
  3. **0.75 秒静默兜底**：对于 5+ 多人服或无配对一代角色在场的情况，在本批次传送静默 `0.75s` 后自动将所有尚未被传送的在场生还者一并补传至最后一个有效机位，确保全队零遗漏。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-45-survivor_slot_mirror.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-45-survivor_slot_mirror.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 将 `l4d2_survivor_slot_mirror.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `l4d2_survivor_slot_mirror.txt` 放入 `left4dead2/addons/sourcemod/gamedata/`。
3. 重启服务器或执行 `sm plugins load l4d2_survivor_slot_mirror`。

## 核心参数与指令（ConVars）

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_slotmirror_enable` | `"1"` (`0 ~ 1`) | 一代地图跨代生还者槽位镜像与兜底补传总开关（`1` = 开启，`0` = 关闭） |
| `l4d2_slotmirror_debug` | `"0"` (`0 ~ 1`) | 是否输出机位落点匹配、镜像配对与批次兜底传送的调试日志 |
