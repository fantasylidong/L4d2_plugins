# [ANNE-STA-08] Veterans 玩家游戏时长查询核心 (`veterans_core`)

> 一句话定位：从 `veterans.sp` 解耦出来的纯净版玩家游戏时长与 Steam 群组成员查询/缓存/Native 提供器（`ripext` 官方 Steam Web API 版，**默认不强制踢出任何玩家**）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-08` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/veterans_core`） |
| **当前版本** | `1.5.0` |
| **作者 / 来源** | `Soroush Falahati`, 东 (`fantasylidong`) · 深度重构与职责解耦 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `ripext`（REST in Pawn HTTP/JSON 扩展）；若服务器未安装 `ripext` 但安装了 `SteamWorks`，请改选 [`ANNE-STA-10` (`veterans_steamworks`)](../veterans_steamworks/README.md) |
| **可选配套模块** | [`ANNE-STA-09` (`veterans_gatekeeper`)](../veterans_gatekeeper/README.md)（独立准入踢人/强制旁观策略） · [`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md)（提供本服游玩时长） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `veterans.smx`、多语言翻译与 `veterans.inc`） | [`ANNE-STA-08-veterans_core.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-08-veterans_core.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`veterans.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/veterans_core/veterans.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`veterans.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/veterans_core/veterans.sp) |
| **公共头文件 (`.inc` Raw)** | 供 `veterans_gatekeeper`、`join` 等模块调用 `Veterans_Get` | [`veterans.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/veterans.inc) |

## 核心功能与解耦架构

- **查询与门禁彻底分离**：许多服务器只想使用 `!time` / `!timeall` 查看玩家总时长与真实对局时长，或用 `Veterans_Get(client, GOURP_MEMBER)` 为本服 Steam 群组成员免除进服弹窗，并不希望踢人。解耦后：
  - `ANNE-STA-08` (`veterans_core`) **只负责查询、缓存与暴露 `Veterans_Get` Native**，绝不主动踢人；
  - 需要设置最低/最高时长门槛踢人或限制旁观时，再叠加加载 [`ANNE-STA-09` (`veterans_gatekeeper`)](../veterans_gatekeeper/README.md) 即可。
- **三维度时长聚合 + 端口隔离磁盘缓存**：
  - 同时获取 Steam 商店总时长（`GetOwnedGames`）、L4D2 统计系统的真实存活对局时长（`Stat.TotalPlayTime.Total`）、最近两周时长、Steam 群组归属（`GetUserGroupList` 对照 `sv_steamgroup`）以及 `l4d_stats` 本服累计时长。
  - 查询结果自动缓存至 `addons/sourcemod/data/veterans_cache_<port>.txt`，大幅降低 Steam Web API 请求频率。
- **100% 安全脱敏**：`l4d2_playtime_apikey` 默认为空字符串 `""`（带有 `FCVAR_PROTECTED` 保护位，不会泄露至 A2S 规则查询）；未配置 API Key 时自动静默跳过外部 HTTP 请求，不会刷屏报错。

## 安装方法

1. 确保服务器已安装 `ripext` 扩展（`addons/sourcemod/extensions/rip.ext.so` 或 `.dll`）。
2. 下载 [`ANNE-STA-08-veterans_core.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-08-veterans_core.zip) 解压覆盖至 `left4dead2/`。
3. 在 `cfg/server.cfg` 中填写你自己在 `https://steamcommunity.com/dev/apikey` 申请的密钥：
   ```cfg
   l4d2_playtime_apikey "在此填入你的32位SteamWebAPIKey"
   ```

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d2_playtime_apikey` | `""` | Steam 开发者 Web API Key（`FCVAR_PROTECTED`，留空则不请求 Steam API） |
| `sm_veterans_enable` | `1` | 是否启用进服自动查询与缓存（`0`=关闭，`1`=开启） |
| `sm_veterans_gameid` | `550` | 查询的 Steam 游戏 AppID（`550` = Left 4 Dead 2） |
| `sm_veterans_cachetime` | `14400` | 本地缓存过期秒数（默认 4 小时） |
| `sm_veterans_excludegroupmembercount` | `2` | 读取 `sv_steamgroup` 前几个组 ID 判定本服群组成员（`0`=全部） |
| `sm_veterans_announce` | `1` | 玩家首次进服时是否公屏播报游戏时长（跨关换图自动防重复刷屏） |
| `!time` / `sm_time` | 所有玩家 | 查看自己的 Steam 总时长、真实对局时长与本服游玩时长 |
| `!timeall` / `sm_timeall` | 通用管理员 (`b`) | 列出当前服内所有真人玩家的完整时长明细 |
| `sm_veterans_clear` / `sm_clear` | 通用管理员 (`b`) | 立即清空本地 `data/veterans_cache_<port>.txt` 缓存 |
