# [FIX-04] ClientPrintf 空通道与早期断连漏回调防崩修复 (`clientprintf_disconnect_fix`)

> 一句话定位：通过 `SourceScramble` 原地修补 Linux `engine_srv.so` 两处底层引擎缺陷——防止向无 `NetChannel` 假客户端调用 `CBaseClient::ClientPrintf` 引发 `0x0` 空指针段错误崩服，并修复客户端在 `SIGNONSTATE_CONNECTED` 握手阶段断连漏发 `ClientDisconnect` 导致的 Bot 槽位身份污染。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `FIX-04` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/clientprintf_disconnect_fix`） |
| **插件文件名** | `l4d2_clientprintf_disconnect_fix.sp` → `l4d2_clientprintf_disconnect_fix.smx` |
| **当前版本** | `1.0` |
| **作者 / 来源** | 东 (fantasylidong) · 原创自研底层引擎补丁 |
| **编译平台** | **仅 Linux (`Linux x86 SRCDS`)** · 针对 `engine_srv.so` 字节校验补丁 \| `spcomp64 1.12.0.7263` |
| **必需依赖** | `sourcescramble` |
| **配套 GameData** | [`gamedata/l4d2_clientprintf_disconnect_fix.txt`](../../../gamedata/l4d2_clientprintf_disconnect_fix.txt)（仅 Linux 引擎签名） |
| **关联项目** | [`EXT-01` (`l4d2_engine_fixes`)](../../../extensions/l4d2_engine_fixes/README.md) · [`EXT-02` (`l4d2_serverinfo_split`)](../../../extensions/l4d2_serverinfo_split/README.md) · [`FIX-05` No Steam Logon 防踢](../block_no_steam_logon/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata`，解压至 Linux 服 `left4dead2/`） | [`FIX-04-clientprintf_disconnect_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/FIX-04-clientprintf_disconnect_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_clientprintf_disconnect_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/clientprintf_disconnect_fix/l4d2_clientprintf_disconnect_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_clientprintf_disconnect_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/clientprintf_disconnect_fix/l4d2_clientprintf_disconnect_fix.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名补丁配置（放入 `addons/sourcemod/gamedata/`） | [`l4d2_clientprintf_disconnect_fix.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_clientprintf_disconnect_fix.txt) |

## 核心功能与 定制增强说明

本插件彻底根治了高并发进出服或网络抖动重连时困扰 Linux L4D2 服务器的著名连环崩溃（Issue `#201`），且**完全基于 `SourceScramble` 静态指令修补，运行时 0-CPU 开销**：

1. **补丁一：`CBaseClient::ClientPrintf::NullNetChannel`（空指针 SIGSEGV 防护）**
   - 原版 `engine_srv.so` 的 `CBaseClient::ClientPrintf` 在 `+0xDD` 处无条件解引用 `0xe8(%esi)`（`m_NetChannel`）。一旦任何扩展或引擎逻辑对 FakeClient（或 `m_NetChannel == NULL` 的半连接槽位）调用 `ClientPrintf`，服务端立即触发 `SIGSEGV @ 0x0` 崩溃。
   - 本补丁将两条 8 字节 `movl $0` 压缩为 `xor %edx,%edx` + 两条 4 字节存储，腾出空间原地注入 `test %eax,%eax; je epilogue` 空指针检查，安全跳过空通道调用。
2. **补丁二：`CGameServer::RemoveClientFromGame::ConnectedCheck`（修复握手期断连槽位污染）**
   - 原版 `CGameServer::RemoveClientFromGame` 在触发 `ClientDisconnect(edict)` 前检查的是 `pClient->IsSpawned()`（`vtable+0x70`，要求 `m_nSignonState > 2`）。
   - 当真实玩家在 `SIGNONSTATE_CONNECTED (2)`（即已通过 `ClientConnect` 将 SourceMod 的 `CPlayer[slot]` 标记为 `m_bConnected=true, m_bFakeClient=false`，但尚未推进到 `SIGNONSTATE_NEW (3)`）时断线或同端口快速重连，`IsSpawned()` 返回 `false` 导致引擎静默释放槽位却**漏发 `ClientDisconnect`**！随后通过 `CreateFakeClient()` 复用该槽位刷出的特感/生还 Bot 会被 SourceMod 误判为真人玩家（`IsFakeClient() == false`），进而诱发 `sendtable.ext.so` 等扩展向 Bot 发送网络打印引发崩服。
   - 本补丁将虚表偏移 `+0x70`（`IsSpawned`）精准修正为 `+0x6C`（`IsConnected`，`m_nSignonState > 1`），确保早期握手断连同样完整触发清理链。

## 安装方法

1. 确保 Linux 服务端已安装 `SourceScramble` 扩展。
2. 下载 [`FIX-04-clientprintf_disconnect_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/FIX-04-clientprintf_disconnect_fix.zip) 解压覆盖至 `left4dead2/` 目录（或手动放置 `.smx` 与 `gamedata/l4d2_clientprintf_disconnect_fix.txt`）。
3. 重启服务器或执行 `sm plugins load l4d2_clientprintf_disconnect_fix`，查看日志出现 `Enabled patch "CBaseClient::ClientPrintf::NullNetChannel"` 与 `Enabled patch "CGameServer::RemoveClientFromGame::ConnectedCheck"` 即代表修补生效。

## 核心参数与指令（ConVars & Commands）

> 本插件为纯引擎内存指令修补插件，加载即自动校验并激活补丁，卸载时自动还原原始指令，**无额外 ConVar 或控制台指令**。
