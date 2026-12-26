# [EXT-01] 引擎防崩与 CFG 解析修复拓展 (`l4d2_engine_fixes`)

> **一句话定位**：零任何 `.smx` 插件耦合、单装即用的 Left 4 Dead 2 原生 C++ 引擎防崩拓展——在 SRCDS 启动最早期自动加载，一次性根治 **Linux `.cfg` UTF-8 中文注释截断误执行**、**控制台 Picker 空指针段错误**、**电锯丢弃悬垂玩家指针炸服**与**移动碰撞缓存 `m_pTraceListData` 野指针炸服**四大引擎层顽疾。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `EXT-01` |
| **所属分类** | 通用独立 C++ 拓展（`extensions/l4d2_engine_fixes`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研独立 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `l4d2_engine_fixes.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `l4d2_engine_fixes.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `l4d2_engine_fixes.autoload` · [`gamedata/l4d2_engine_fixes.games.txt`](../../gamedata/l4d2_engine_fixes.games.txt) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`EXT-01-l4d2_engine_fixes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-01-l4d2_engine_fixes.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_engine_fixes.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_engine_fixes/bin/l4d2_engine_fixes.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_engine_fixes.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_engine_fixes/bin/l4d2_engine_fixes.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`l4d2_engine_fixes.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_engine_fixes/l4d2_engine_fixes.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`l4d2_engine_fixes.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_engine_fixes.games.txt) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_engine_fixes/extension.cpp) |

---

## 三、四大引擎防崩补丁详解

1. **Linux `.cfg` UTF-8 中文注释防截断 (`l4d2_fix_cfg_utf8`)**：
   - **成因**：Linux `engine_srv.so!COM_ParseLine` 使用有符号字节扩展指令 `movsbl (0F BE)` 读取字符；UTF-8 中文字节（`0x80..0xFF`）被扩展为负数（`< ' '`），导致引擎把中文注释切碎并把注释后半段的英文单词当作独立控制台命令误执行。
   - **修复**：启动时校验字节锚点后，将 4 处 `movsbl` 原地替换为无符号 `movzbl (0F B6)`（支持通过 ConVar 热回滚原始字节）。
2. **服务端控制台 Picker 命令空指针防崩 (`l4d2_fix_picker_null`)**：
   - **成因**：`FindPickerEntityClass` / `FindPickerEntity` / `FindEntityClassForward` 无条件解引用 `CBasePlayer*`；当服务端控制台、RCON 或 `.cfg` 在无玩家上下文下触发 `jockey` / `jockeyme` 等命令时立即 `SIGSEGV` 崩溃。
   - **修复**：在 C++ 入口拦截 `NULL` 玩家指针并安全返回 `nullptr`。
3. **电锯掉落悬垂玩家指针防护 (`l4d2_fix_chainsaw_drop`)**：
   - **成因**：`CChainsaw` 内部缓存了裸指针 `m_pPlayer (+0x1804)`，仅在 `Deploy/Holster` 更新而未在 `Drop` 清零；当前持有人退服或临时 Bot 销毁后，另一名生还者拾取但未切出电锯即再次触发 `CChainsaw::Drop` 时，`RumbleEffect()` 会解引用已释放的玩家指针炸服。
   - **修复**：在 `CChainsaw::Drop` 前后调用 `CChainsaw::UpdateOwnerAndViewmodel()`，从安全的 `m_hOwner` 句柄同步并在掉落后彻底清零 `m_pPlayer` / `m_pViewModel`。
4. **移动碰撞缓存跨阶段悬垂指针防护 (`l4d2_fix_tracelist_guard`)**：
   - **成因**：`CGameMovement::SetupMovementBounds` 将玩家周边实体的裸指针缓存进 `m_pTraceListData (+0x7cc)`，但 `ProcessMovement` 结束时从未清空；若同一 Tick 后续实体 Think 阶段销毁了缓存内的实体，旋转门/推力实体触发 `CTerrorGameMovement::UnblockPusher` 时复用该过期列表即触发 `GetRefEHandle()` 虚表野指针崩溃。
   - **修复**：在最外层 `ProcessMovement` 退出时立即调用 `ITraceListData::Reset()`，并在 `UnblockPusher` 期间临时走实时碰撞查询。

---

## 四、安装与核验步骤

1. 下载 [`EXT-01-l4d2_engine_fixes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-01-l4d2_engine_fixes.zip)，直接解压覆盖至服务端 `left4dead2/` 目录。
2. **重启 SRCDS 进程**以在启动期自动挂载拓展。
3. 在服务端控制台或 RCON 执行：
   ```text
   sm exts list
   sm_l4d2_engine_fixes_status
   ```
   确认版本号为 `1.0.0`，且 `errors=0`、各项补丁与 Detour 处于激活状态。

---

## 五、ConVars 与诊断命令

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_fix_cfg_utf8` | `1` | Linux `COM_ParseLine` UTF-8 中文注释防截断原地补丁（`0` 实时恢复原始字节） |
| `l4d2_fix_picker_null` | `1` | 控制台 Picker 命令空玩家指针防崩开关 |
| `l4d2_fix_chainsaw_drop` | `1` | `CChainsaw::Drop` 悬垂玩家/视角模型指针同步清理防崩开关 |
| `l4d2_fix_tracelist_guard` | `1` | `CGameMovement::ProcessMovement` / `UnblockPusher` 碰撞缓存野指针防护开关 |
| `sm_l4d2_engine_fixes_status` | *(命令)* | 打印拓展版本、4 项补丁/Detour 挂载状态及累计拦截计数 |
