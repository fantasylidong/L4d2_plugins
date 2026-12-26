# [EXT-03] 推击救 Jockey 与高 Tick 滞后补偿修复拓展 (`l4d2_shove_fixes`)

> **一句话定位**：Linux 与 Windows 双端全支持的独立原生 C++ 推击手感修复拓展——补齐原版引擎遗漏的**推击被骑队友解救 Jockey**（覆盖 `z_gun_survivor_friend_push 0`、队友腾空、侧向偏角 >18.2° 及手持药丸/肾上腺素推击），并修复 **60/100-tick 高刷新率服点按 M2 推击中后段丢失滞后补偿**导致推不中特感的底层缺陷。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `EXT-03` |
| **所属分类** | 通用独立 C++ 拓展（`extensions/l4d2_shove_fixes`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研独立 C++ 拓展 |
| **编译平台** | **双端原生 32-bit x86**<br>• Linux: `l4d2_shove_fixes.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• Windows: `l4d2_shove_fixes.ext.2.l4d2.dll` (`MSVC x86`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`) |
| **配套文件** | `l4d2_shove_fixes.autoload` · [`gamedata/l4d2_shove_fixes.games.txt`](../../gamedata/l4d2_shove_fixes.games.txt) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | Linux & Windows 通用（含 `.so` + `.dll` + `.autoload` + `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`EXT-03-l4d2_shove_fixes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-03-l4d2_shove_fixes.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_shove_fixes.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_shove_fixes/bin/l4d2_shove_fixes.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_shove_fixes.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_shove_fixes/bin/l4d2_shove_fixes.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`l4d2_shove_fixes.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_shove_fixes/l4d2_shove_fixes.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`l4d2_shove_fixes.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_shove_fixes.games.txt) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_shove_fixes/extension.cpp) |

---

## 三、两项推击底层修复详解

1. **推击被骑队友精准转发解救 Jockey (`l4d2_fix_jockey_shove_rescue`)**：
   - **引擎缺陷 A (`CTerrorWeapon::OnHit`)**：原版引擎在检查 `z_gun_survivor_friend_push` 前会把推中队友转发给 `m_pounceAttacker`（Hunter）和 `m_pummelAttacker`（Charger），却把 `m_jockeyAttacker` 写在了 `z_gun_survivor_friend_push == 0` 的早退分支之后且漏掉了 `OnStunned`，导致竞技/多特服推中队友身体却救不下头顶的 Jockey。
   - **引擎缺陷 B (`CTerrorWeapon::TestSwingCollision` & 腰带物品)**：当被骑队友正在下台阶/跳跃腾空（`GetGroundEntity() == NULL`）、偏离准星中心超过 `z_gun_survivor_shove_dot`（`0.95` ≈ `18.2°`），或施救者手持药丸/肾上腺素/投掷物（`CBaseBeltItem::OnHit` 对队友直接返回 `false`）时，引擎只把队友记入 `MarkAsHit` 却根本不进 `CTerrorWeapon::OnHit`。
   - **双层闭环修复**：同时挂接 `OnHit` 与 `TestSwingCollision`，一旦扇形挥击命中仍被 Jockey 骑乘的队友且该次挥击尚未命中该 Jockey，即按引擎原版 Hunter/Charger 解救流程通过虚表调用 `weapon->OnHit` 转发给 Jockey（完整保留 `Left4DHooks` 及所有插件的推击事件回调）。
2. **60/100-tick 点按右键推击全程滞后补偿 (`l4d2_fix_shove_lagcomp`)**：
   - **成因**：`CTerrorPlayer::WantsLagCompensationOnEntity` 仅在当前 `CUserCmd::buttons` 含有 `IN_ATTACK | IN_ATTACK2` 时开启滞后补偿；玩家点按一下右键（持续 ~50ms）即可触发长达 `0.2s` 的 `CTerrorWeapon::DoSwing()` 持续挥击扫掠，在 100-tick 服第 6~20 Tick 期间按键已松开，引擎直接关闭了滞后补偿，造成高延迟或高速移动特感“贴脸推空”。
   - **修复**：在存活生还者执行 `CTerrorWeapon::DoSwing()` 的当前调用栈内为 `WantsLagCompensationOnEntity` 临时补齐 `IN_ATTACK2` 标志位，平时开枪与近战左键仅需 1 次指针比较快速放行，零额外开销。

---

## 四、安装与核验步骤

1. 下载 [`EXT-03-l4d2_shove_fixes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-03-l4d2_shove_fixes.zip)，直接解压覆盖至服务端 `left4dead2/` 目录。
2. **重启 SRCDS 进程**使拓展在启动期挂载。
3. 在服务端控制台执行：
   ```text
   sm exts list
   sm_l4d2_shove_fixes_status
   ```
   确认 `jockey_rescue(cvar=1 detours=1/1 hitOffs=1)` 与 `lagcomp(cvar=1 detours=1/1)` 全部就绪。

---

## 五、ConVars 与诊断命令

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_fix_jockey_shove_rescue` | `1` | 启用推击被骑队友转发解救 Jockey（含 `OnHit` 与 `TestSwingCollision` 双层兜底） |
| `l4d2_fix_shove_lagcomp` | `1` | 在 `CTerrorWeapon::DoSwing()` 全挥击窗口保持滞后补偿有效 |
| `sm_l4d2_shove_fixes_status` | *(命令)* | 打印拓展版本、4 个 Detour 与武器命中数组偏移状态及累计触发次数 |
