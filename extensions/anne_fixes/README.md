# [ANNE-EXT-01] Anne 引擎与碰撞修复聚合拓展 (`anne_fixes`)

> **一句话定位**：专为 Left 4 Dead 2 编写的 SourceMod 原生 C++ 扩展，在服务端启动最早期自动加载，一次性提供 **7 项引擎层常驻崩溃/截断/机制补丁**，并将 **11 个高频碰撞过滤、移动射击、呕吐 Hitbox 与可靠单播音效热路径**下沉至原生 C++。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `ANNE-EXT-01` |
| **所属分类** | 原生与定制 C++ 拓展（`extensions/anne_fixes`） |
| **当前版本** | `1.5.0` |
| **作者 / 来源** | 东 (`AnneHappy`) · 原创自研 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `anne_fixes.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `anne_fixes.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `anne_fixes.autoload` · [`gamedata/anne_fixes.games.txt`](../../gamedata/anne_fixes.games.txt) · [`include/anne_fixes.inc`](../../include/anne_fixes.inc) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata` + `.inc`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-EXT-01-anne_fixes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-01-anne_fixes.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`anne_fixes.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_fixes/bin/anne_fixes.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`anne_fixes.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_fixes/bin/anne_fixes.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`anne_fixes.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_fixes/anne_fixes.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`anne_fixes.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/anne_fixes.games.txt) |
| **SourcePawn 头文件 (`.inc` Raw)** | 供二次开发编译插件使用 (`addons/sourcemod/scripting/include/`) | [`anne_fixes.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_fixes.inc) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/anne_fixes/extension.cpp) |

---

## 三、核心修复与架构边界

### 1. 引擎层独立常驻修复（加载即生效，无需任何 `.smx` 插件）

1. **Linux `.cfg` UTF-8 中文注释防截断 (`anne_fixes_cfg_utf8_fix`)**：原地修补 `engine_srv.so!COM_ParseLine` 4 处有符号字节读取指令（`movsbl` → `movzbl`），彻底根治 Linux 服务端解析含中文注释 `.cfg` 时吞字节并把后续英文当作控制台命令误执行的顽疾。
2. **服务端控制台 Picker 命令空指针防崩 (`anne_fixes_picker_null_guard`)**：拦截无玩家上下文时调用 `jockey` / `jockeyme` 等调试命令传入 `NULL` 指针导致的 `FindPickerEntity*` `SIGSEGV` 段错误。
3. **`SendServerInfo` 字符串表基线分片防溢出 (`anne_fixes_serverinfo_split`)**：当大型三方地图缺失字典导致网络字符串表基线即将突破 `228,000 B` (`NET_MAX_PAYLOAD`) 时，自动刷入 `CNetChan` 可靠分片流，根治 `Host_Error: Overflow error writing string table baseline Scenes` 炸服。
4. **电锯掉落悬垂玩家指针防护 (`anne_fixes_chainsaw_drop_guard`)**：在 `CChainsaw::Drop` 前后同步并清零 `m_pPlayer` / `m_pViewModel`，消除未切出电锯跨持有人丢弃触发 `RumbleEffect` 野指针崩溃。
5. **移动碰撞缓存跨阶段悬垂指针防护 (`anne_fixes_tracelist_guard`)**：在 `CGameMovement::ProcessMovement` 退出时立即 `Reset()` `m_pTraceListData`，并在旋转门/推力实体 `UnblockPusher` 期间走实时射线，防止访问已销毁实体裸指针崩溃。
6. **推击被骑队友转发解救 Jockey (`anne_fixes_jockey_shove_rescue`)**：Linux / Windows 双端补齐 `CTerrorWeapon::OnHit` 与 `TestSwingCollision` 对 `m_jockeyAttacker` 的推击转发（覆盖队友腾空、偏角 >18.2° 及手持药丸/针推击场景）。
7. **100-tick 点按右键推击滞后补偿延续 (`anne_fixes_shove_lagcomp`)**：Linux / Windows 双端在 `CTerrorWeapon::DoSwing()` 挥击窗口全程保持滞后补偿有效，解决高 Tick 服点按 M2 中后段丢失滞后补偿导致推不中特感的问题。

### 2. 高频插件热路径原生接管与解耦设计

- **M1 碰撞过滤聚合 (`anne_fixes_passfilter`)**：单个 C++ Detour + `O(1)` 实体标签数组统一处理特感梯碰撞、石头/舌头穿普感、Jockey 卡梯、Tank 挥拳挡尸、舌头穿队友与 Spitter 痰液扩散 6 条规则，省去高频跨虚拟机 `CH_PassFilter` 回调。
- **M2 移动与射击 (`anne_fixes_rocketjump` / `firebullets` / `ladderblock`)**：原生接管踩特感火箭跳修复、移动开火子弹起点修正与爬梯防堵推开。
- **M3 呕吐 Hitbox (`anne_fixes_vomit_hitboxes`)**：使 Boomer 呕吐穿透已中胆汁的倒地/被控生还者，消除喷吐期散弹枪射线帧耗时尖峰。
- **可靠单播音效通道 (`anne_fixes_reliable_sound`)**：通过 `SVC_Sounds` 可靠网络流向单个客户端精准发送/停止音效（供 `ANNE-FUN-04` `hitsound` 调用，避免高并发连射丢音）。

> **伴生插件保留说明**：M1 / M2 / M3 模块遵循**按伴生 `.smx` 插件注册激活**的解耦契约——当对应修复插件加载时自动接管热路径（原 `.smx` 自动摘除自身高开销 Hook），当某模式卸载该 `.smx` 或将对应 ConVar 热切为 `0` 时立即无感回退，因此请保留需要的伴生 `.smx` 插件以便按模式灵活控制。

---

## 四、安装与升级步骤

1. **推荐完整包安装**：下载 [`ANNE-EXT-01-anne_fixes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-EXT-01-anne_fixes.zip)，直接解压覆盖到服务端 `left4dead2/` 目录。
2. **重启进程**：首次安装或替换 `.so` / `.dll` 二进制后，**必须完整重启 SRCDS 进程**（Linux `dlopen` 对同名已加载共享库热重载可能复用旧内存镜像）。
3. **运行期核验**：在服务端控制台或 RCON 执行：
   ```text
   sm exts list
   sm_anne_fixes_status
   ```
   确认版本号为 `1.5.0`，且各引擎补丁与 Detour 状态均为 `ready=1 / detour=1`。

---

## 五、ConVars、诊断命令与 SourcePawn Natives

### 1. ConVars 与控制台命令（全部支持运行期 RCON `0/1` 热切换）

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `anne_fixes_cfg_utf8_fix` | `1` | Linux `COM_ParseLine` UTF-8 中文注释防截断原地补丁（`0` 实时恢复原始字节） |
| `anne_fixes_picker_null_guard` | `1` | 控制台 Picker 命令空玩家指针防崩 |
| `anne_fixes_serverinfo_split` | `1` | `SendServerInfo` 字符串表基线超 228KB 前自动分片发送防炸服 |
| `anne_fixes_chainsaw_drop_guard` | `1` | `CChainsaw::Drop` 悬垂玩家指针清理防崩 |
| `anne_fixes_tracelist_guard` | `1` | `ProcessMovement` / `UnblockPusher` 碰撞缓存野指针防护 |
| `anne_fixes_jockey_shove_rescue` | `1` | 推击被骑队友转发解救 Jockey |
| `anne_fixes_shove_lagcomp` | `1` | 100-tick 点按 M2 挥击全程滞后补偿保持 |
| `anne_fixes_passfilter` | `1` | M1 6 项 `PassServerEntityFilter` 碰撞过滤原生聚合开关 |
| `anne_fixes_rocketjump` | `1` | M2 踩特感/投射物火箭跳修复原生接管开关 |
| `anne_fixes_firebullets` | `1` | M2 移动开火位置修正原生接管开关 |
| `anne_fixes_ladderblock` | `1` | M2 爬梯防堵推开原生接管开关 |
| `anne_fixes_vomit_hitboxes` | `1` | M3 Boomer 呕吐穿透已中胆汁倒地/被控生还者原生接管开关 |
| `anne_fixes_reliable_sound` | `1` | 可靠单播音效发送通道开关 |
| `sm_anne_fixes_status` | *(命令)* | 打印扩展版本、各 Detour/补丁状态、实体标签统计与命中计数 |

### 2. 对外 SourcePawn Native 接口（`include/anne_fixes.inc`）

- 模块控制：`AnneFixes_IsModuleActive`、`AnneFixes_SetPassFilterRule`、`AnneFixes_SetModulePlugin`
- 状态同步：`AnneFixes_SetCollisionAdjustConfig`、`AnneFixes_SetClientPulled`、`AnneFixes_ResetPulled`、`AnneFixes_SetTongueBlockConfig`、`AnneFixes_ClearSpitFilterClasses`、`AnneFixes_AddSpitFilterClass`、`AnneFixes_SetSpitDetonateEntity`、`AnneFixes_SetLadderBlockConfig`、`AnneFixes_SetClientCharging`、`AnneFixes_ResetCharging`
- 可靠音效：`AnneFixes_IsReliableSoundAvailable`、`AnneFixes_EmitSoundToClientReliable`、`AnneFixes_StopSoundToClient`
