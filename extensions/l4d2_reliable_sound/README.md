# [EXT-04] 可靠单播音效通道拓展 (`l4d2_reliable_sound`)

> **一句话定位**：零二进制 Detour、Linux & Windows 永久免更新签名的原生 C++ 可靠单播音效拓展——通过自定义 `IsReliable() == true` 的 `IRecipientFilter` 与 `SH_CALL(IEngineSound::EmitSound)`，向单个客户端走 `SVC_Sounds` 可靠网络流精准发送音效及单播 `SND_STOP`，彻底解决冲锋枪/散弹枪高频连射时 `EmitSoundToClient` 丢音以及引擎 `StopSound` 全服广播串音的问题。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `EXT-04` |
| **所属分类** | 通用独立 C++ 拓展（`extensions/l4d2_reliable_sound`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研独立 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `l4d2_reliable_sound.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `l4d2_reliable_sound.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `l4d2_reliable_sound.autoload` · [`gamedata/l4d2_reliable_sound.games.txt`](../../gamedata/l4d2_reliable_sound.games.txt) · [`include/l4d2_reliable_sound.inc`](../../include/l4d2_reliable_sound.inc) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata` + `.inc`，解压覆盖至 `left4dead2/` 即可） | [`EXT-04-l4d2_reliable_sound.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-04-l4d2_reliable_sound.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_reliable_sound.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_reliable_sound/bin/l4d2_reliable_sound.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_reliable_sound.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_reliable_sound/bin/l4d2_reliable_sound.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`l4d2_reliable_sound.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_reliable_sound/l4d2_reliable_sound.autoload) |
| **配套 GameData (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_reliable_sound.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_reliable_sound.games.txt) |
| **SourcePawn 头文件 (`.inc` Raw)** | 供二次开发编译插件使用 (`addons/sourcemod/scripting/include/`) | [`l4d2_reliable_sound.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_reliable_sound.inc) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_reliable_sound/extension.cpp) |

---

## 三、技术亮点与安全护栏

1. **彻底绕过不可靠快照队列与丢包**：SourceMod 标准 `EmitSoundToClient` 使用 `CellRecipientFilter`（`m_IsReliable = false`），音效进入 `CGameClient::m_Sounds` 不可靠队列，不仅受 UDP 快照抖动影响，在高并发命中（如 Uzi / 霰弹枪集中爆头）时极易吞音。本拓展直接构造 `IsReliable() == true` 的单客户端过滤器，由引擎写入可靠 `CNetChan` 数据流。
2. **`SH_CALL` 直达引擎，防止第三方 SoundHook 降级**：通过 Metamod `SH_CALL` 直接调用底层 `CEngineSoundServer::EmitSound`，绕过 `AddNormalSoundHook` 中其他插件返回 `Plugin_Changed` 时把可靠过滤器意外替换回普通不可靠过滤器的隐患。
3. **真正的单客户端 `SND_STOP`**：引擎原生 `IEngineSound::StopSound` 会向全服所有玩家广播停止指令，而 `L4D2_StopSoundToClient` 仅向指定玩家的可靠通道发送合法的 `SND_STOP` 增量包，互不干扰。
4. **严格的预缓存与协议位宽校验**：实时查询 `soundprecache` 字符串表与 `SoundInfo_t` 协议编码边界（`channel 0..7`、`flags 9-bit`、`SND_STOP` 互斥校验），杜绝未预缓存样本触发客户端报错或协议错位。

---

## 四、安装与核验步骤

1. 下载 [`EXT-04-l4d2_reliable_sound.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-04-l4d2_reliable_sound.zip)，解压覆盖至服务端 `left4dead2/` 目录（支持启动自动加载，也支持 `sm exts load l4d2_reliable_sound` 热加载）。
2. 在控制台执行：
   ```text
   sm exts list
   sm_l4d2_reliable_sound_status
   ```
   确认 `ready=1 engineSound=1 stringTables=1`。

---

## 五、ConVars、命令与 SourcePawn Native API

### 1. ConVars 与诊断命令

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_reliable_sound_enable` | `1` | 启用原生可靠单播音效发送（设为 `0` 时调用方插件可无感回退至 `SDKTools` `EmitSoundToClient`） |
| `sm_l4d2_reliable_sound_status` | *(命令)* | 打印接口就绪状态、当前地图 `soundprecache` 条目数及累计发送/停止/跳过计数 |

### 2. 对外 SourcePawn Natives（`include/l4d2_reliable_sound.inc`，库名 `"l4d2_reliable_sound"`）

- `native bool L4D2_IsReliableSoundAvailable();`
- `native bool L4D2_EmitSoundToClientReliable(int client, const char[] sample, int entity = -2, int channel = 6, int level = 75, int flags = 0, float volume = 1.0, int pitch = 100, int speakerentity = -1, float soundtime = 0.0);`
- `native bool L4D2_StopSoundToClient(int client, int entity, int channel, const char[] sample);`
