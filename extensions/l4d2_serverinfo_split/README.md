# [EXT-02] SendServerInfo 字符串表分片防炸服拓展 (`l4d2_serverinfo_split`)

> **一句话定位**：专为多三方地图 L4D2 服务器打造的独立原生 C++ 网络分片修复拓展——当玩家进服 `CBaseClient::SendServerInfo` 打包字符串表基线即将突破 `228,000 B` (`NET_MAX_PAYLOAD`) 时，自动将已完成的数据块提前刷入 `CNetChan` 有序可靠分片流，100% 兼容原版客户端且彻底根治 `Host_Error: Overflow error writing string table baseline Scenes` 炸服。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `EXT-02` |
| **所属分类** | 通用独立 C++ 拓展（`extensions/l4d2_serverinfo_split`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研独立 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `l4d2_serverinfo_split.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `l4d2_serverinfo_split.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `l4d2_serverinfo_split.autoload` · [`gamedata/l4d2_serverinfo_split.games.txt`](../../gamedata/l4d2_serverinfo_split.games.txt) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`EXT-02-l4d2_serverinfo_split.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-02-l4d2_serverinfo_split.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_serverinfo_split.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_serverinfo_split/bin/l4d2_serverinfo_split.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_serverinfo_split.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_serverinfo_split/bin/l4d2_serverinfo_split.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`l4d2_serverinfo_split.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_serverinfo_split/l4d2_serverinfo_split.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`l4d2_serverinfo_split.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_serverinfo_split.games.txt) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_serverinfo_split/extension.cpp) |

---

## 三、工作原理与客户端零改动兼容性

- **崩溃根因**：L4D2 引擎在 `CBaseClient::SendServerInfo` 中把 `SVC_Print`、`SVC_ServerInfo`、`NET_Tick`、`NET_SetConVar`、全部网络字符串表基线以及 `NET_SignonState` 一次性塞入同一个 `228,000` 字节的栈上 `bf_write` 缓冲区。当运行未打包 `stringtable_dictionary.dct` 的大型三方图（如 `l4d2_ic_2_1`、`l4d2_ic2_2`）或声景/模型较多的地图时，序列化到 `Scenes` 表即溢出缓冲区并直接触发服务端 `Host_Error` 崩服。
- **无损分片机制**：本拓展在 Linux `engine_srv.so` 层拦截 `CBaseClient::SendServerInfo` 与 `SVC_CreateStringTable::WriteToBuffer`；每当下一个字符串表的精确比特长度加上 `4 KB` 安全余量超过当前 `SV_SendServerinfo->msg` 剩余空间时，提前调用 `CNetChan::CreateFragmentsFromBuffer(..., FRAG_NORMAL_STREAM)` 将已写入的完整网络消息推入有序可靠队列并重置缓冲区。原版客户端按顺序解码多个可靠分片块，无需安装任何客户端补丁。

---

## 四、安装与核验步骤

1. 下载 [`EXT-02-l4d2_serverinfo_split.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-02-l4d2_serverinfo_split.zip)，直接解压覆盖至服务端 `left4dead2/` 目录。
2. **重启 SRCDS 进程**使拓展在启动期挂载。
3. 在控制台执行：
   ```text
   sm exts list
   sm_l4d2_serverinfo_split_status
   ```
   确认输出 `ready=1 detours=1/1 errors=0`；加载大型三方图后可从 `flushes` 与 `maxBytes` 观察实际分片统计。

---

## 五、ConVars 与诊断命令

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_serverinfo_split` | `1` | 启用 `SendServerInfo` 字符串表基线超 228KB 前自动分片刷入可靠流（`0` 关闭） |
| `sm_l4d2_serverinfo_split_status` | *(命令)* | 打印 Detour 就绪状态、累计进服调用数、触发分片客户端数、分片次数与历史最大单次基线字节数 |
