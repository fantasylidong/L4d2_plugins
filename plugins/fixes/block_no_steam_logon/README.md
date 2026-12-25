# [ANNE-FIX-06] No Steam Logon 瞬断防踢保护 (`block_no_steam_logon`)

> 一句话定位：通过 `DHooks` 拦截 `CSteam3Server::OnValidateAuthTicketResponseHelper`，精准豁免因 Steam 社区接口瞬断引发的响应码 `1`（未连接 Steam）与 `6`（票据被取消）误踢掉线，同时完整保留 VAC 封禁、无授权许可及真实网络超时断线处理。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-06` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/block_no_steam_logon`） |
| **插件文件名** | `l4d2_block_no_steam_logon.sp` → `l4d2_block_no_steam_logon.smx` |
| **当前版本** | `1.2.4-anne` |
| **作者 / 来源** | blueblur, AnneHappy · Anne 生产服加固版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks` |
| **配套 GameData** | [`gamedata/l4d2_block_no_steam_logon.txt`](../../../gamedata/l4d2_block_no_steam_logon.txt)（含 Linux & Windows 双端签名与偏移） |
| **日志与接口** | 独立审计日志 `addons/sourcemod/logs/l4d2_block_no_steam_logon.log`；注册库 `l4d2_block_no_steam_logon` 及全局回调 `OnValidateAuthTicketResponseHelper` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与双端 `gamedata`，解压至 `left4dead2/`） | [`ANNE-FIX-06-block_no_steam_logon.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-06-block_no_steam_logon.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_block_no_steam_logon.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/block_no_steam_logon/l4d2_block_no_steam_logon.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_block_no_steam_logon.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/block_no_steam_logon/l4d2_block_no_steam_logon.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名文件（放入 `addons/sourcemod/gamedata/`） | [`l4d2_block_no_steam_logon.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_block_no_steam_logon.txt) |

## 核心功能与 Anne 增强说明

1. **精准过滤良性 Steam 掉线，绝不放行恶意/违规会话**：
   - 国内或跨区玩家在游玩途中常因 Steam 好友网络短暂重连（尤其是周三例行维护或节点抖动）收到 `No Steam logon` 被整局强制踢出。
   - 本插件仅拦截 `k_EAuthSessionResponseUserNotConnectedToSteam (1)` 与 `k_EAuthSessionResponseAuthTicketCanceled (6)` 两种会话抖动码；对于 `NoLicenseOrExpired (2)`、`VACBanned (3)`、`LoggedInElseWhere (4)`、`AuthTicketInvalid (7/8)` 等异常仍交由原版引擎正常拒绝踢出。
2. **真实网络死连接超时清理（`CNetChan::IsTimingOut`）**：
   - 当玩家确因客户端崩溃或拔网线导致 `INetChannel::IsTimingOut()` 为真时，主动调用 `CBaseClient::Disconnect("%s timed out.")` 释放槽位，防止产生幽灵假在线玩家。
3. **Anne `1.2.4-anne` 改进**：
   - 清理 `FCVAR_NOTIFY` 防止挤压服务端 `A2S_RULES` 响应包体积；双端兼容 `CBaseClient` 玩家名安全读取（Linux 优先走 `CBaseClient::GetClientName` 并在空名时回退内存偏移读取），完整记录审计日志。

## 安装方法

1. 确保服务器已启用 `DHooks` 扩展。
2. 下载 [`ANNE-FIX-06-block_no_steam_logon.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-06-block_no_steam_logon.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d2_block_no_steam_logon`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 范围 | 说明 |
| --- | --- | --- | --- |
| `l4d2_block_no_steam_logon_enable` | `1` | `0 / 1` | 是否拦截 Steam 验证响应码 `1` 与 `6` 引发的掉线踢出（`1`=开启保护，`0`=仅记录日志不拦截） |
| `l4d2_block_no_steam_logon_check_timeout` | `1` | `0 / 1` | 收到验证失败回调时若客户端网络通道已处于 `IsTimingOut` 状态，是否立即按超时断开清理槽位 |
| `l4d2_block_no_steam_logon_version` | `1.2.4-anne` | 只读 | 插件版本号标识 |
