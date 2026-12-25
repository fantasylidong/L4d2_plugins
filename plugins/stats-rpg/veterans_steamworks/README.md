# [ANNE-STA-10] Veterans 玩家游戏时长查询核心 — SteamWorks 版 (`veterans_steamworks`)

> 一句话定位：专为**未安装 `ripext`、仅安装 `SteamWorks` 扩展**的服务器重构的时长查询核心，支持 `SteamWorks` 直连官方 Steam Web API 解析时长与群组，与 `veterans_core` 100% 接口兼容。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-10` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/veterans_steamworks`） |
| **当前版本** | `1.5.0` |
| **作者 / 来源** | `Soroush Falahati`, 东 (`fantasylidong`) · 历史遗产重构升级 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `SteamWorks` 扩展（无需 `ripext`） |
| **可选配套模块** | [`ANNE-STA-09` (`veterans_gatekeeper`)](../veterans_gatekeeper/README.md) · [`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md) |
| **互斥提示** | 与 `ripext` 版 [`ANNE-STA-08` (`veterans_core`)](../veterans_core/README.md) 同注册 `"veterans"` 库，**按服务器已安装的 HTTP 扩展二选一即可** |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `veterans_steamworks.smx`、多语言翻译与 `veterans.inc`） | [`ANNE-STA-10-veterans_steamworks.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-10-veterans_steamworks.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`veterans_steamworks.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/veterans_steamworks/veterans_steamworks.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`veterans_steamworks.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/veterans_steamworks/veterans_steamworks.sp) |
| **公共头文件 (`.inc` Raw)** | 供 `veterans_gatekeeper`、`join` 调用 `Veterans_Get` | [`veterans.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/veterans.inc) |

## 核心功能与重构说明

- **摆脱对私有 PHP 中转脚本的强依赖**：旧版 `veterans2.sp` 只能请求私有的 `queryPlaytime.php`。新版重构后，只要配置官方 `l4d2_playtime_apikey`，即可直接通过 `SteamWorks` 请求 `api.steampowered.com` 官方 `IPlayerService/GetOwnedGames`、`GetUserStatsForGame` 与 `GetUserGroupList` 接口并在 SourcePawn 内部直接提取时长字段，零外部脚本、零 `ripext`！
- **兼容自建中转代理（可选）**：对于国内直连 `api.steampowered.com` 不稳定的机器，仍保留 `sm_veterans_url`（默认为空 `""`）支持接入服主自建的 `|总时长|两周时长|群组标记|` 格式反代接口。
- **完整提供 `Veterans_Get` Native 与 `!time` 指令**：与 [`ANNE-STA-09` (`veterans_gatekeeper`)](../veterans_gatekeeper/README.md) 无缝组合实现准入门禁。

## 安装方法

1. 确保服务器已加载 `SteamWorks` 扩展。
2. 下载 [`ANNE-STA-10-veterans_steamworks.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-10-veterans_steamworks.zip) 解压覆盖至 `left4dead2/`（请勿同时加载 `veterans.smx`）。
3. 在 `cfg/server.cfg` 中配置 `l4d2_playtime_apikey`（或配置 `sm_veterans_url` 自建代理地址）；如需踢人/旁观准入限制，再同步启用 [`ANNE-STA-09` (`veterans_gatekeeper`)](../veterans_gatekeeper/README.md)。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d2_playtime_apikey` | `""` | Steam 开发者 Web API Key（`FCVAR_PROTECTED`，设置后优先直连官方 Steam API） |
| `sm_veterans_url` | `""` | 可选自建时长查询代理端点 URL（`FCVAR_PROTECTED`，仅在未填 API Key 时生效） |
| `sm_veterans_enable` | `1` | 是否启用进服时长查询与缓存 |
| `sm_veterans_gameid` | `550` | 查询的 Steam 游戏 AppID（`550` = L4D2） |
| `sm_veterans_timeout` | `10` | `SteamWorks` HTTP 请求超时秒数 |
| `sm_veterans_cachetime` | `14400` | 本地缓存过期秒数（默认 4 小时） |
| `sm_veterans_groupid` | `""` | 豁免 Steam 群组 ID（留空自动读取 `sv_steamgroup`） |
| `sm_veterans_announce` | `1` | 玩家首次进服时是否公屏播报时长概览 |
| `!time` / `sm_time` | 所有玩家 | 查看自己的总时长、真实对局时长与本服游玩时长 |
| `!timeall` / `sm_timeall` | 通用管理员 (`b`) | 列出当前服务器内全部真人玩家的时长明细 |
| `sm_veterans_clear` / `sm_clear` | 通用管理员 (`b`) | 清空本地玩家时长缓存文件 |
