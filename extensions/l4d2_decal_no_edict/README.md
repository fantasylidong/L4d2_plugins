# [EXT-07] 贴花实体免 Edict 槽位防炸服拓展 (`l4d2_decal_no_edict`)

> **一句话定位**：**零 Detour、零画面损失、零玩法副作用**的 Left 4 Dead 2 原生 C++ 引擎补丁拓展——通过 1 字节锚点校验补丁将地图贴花工厂 `infodecal`（`CDecal`）与 `info_projecteddecal`（`CProjectedDecal`）标记为 `EFL_SERVER_ONLY`，使其走引擎自带的非网络实体池（`2048..4095`），**彻底免占 2048 网络 Edict 槽位**。客户端所有墙面/地面贴花 100% 原样渲染，单图读图峰值最高立省近 **1000 个 Edict**，一劳永逸根治《切尔诺贝利：第一章》`ch04_pripyat03` 等高贴花三方图在 `+maxplayers 31` 多人服切图时必崩的 **`ED_Alloc: no free edicts`** 炸服顽疾。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `EXT-07` |
| **所属分类** | 通用独立 C++ 拓展（`extensions/l4d2_decal_no_edict`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研独立 C++ 拓展 |
| **编译平台** | **Linux 原生 32-bit x86**<br>• Linux: `l4d2_decal_no_edict.ext.2.l4d2.so` (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc -Wl,--strip-debug`)<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod SDK 1.12` (`SMINTERFACE_EXTENSIONAPI_VERSION = 8`, `hl2sdk-l4d2`)<br>• 源码兼容 Windows MSVC 编译（Windows 端以待机模式安全加载，不修改内存） |
| **配套文件** | `l4d2_decal_no_edict.autoload` · [`gamedata/l4d2_decal_no_edict.games.txt`](../../gamedata/l4d2_decal_no_edict.games.txt) |
| **关联推荐** | [`FIX-01` 实体压力安全清理器 (`anne_entity_cleaner`)](../../plugins/fixes/anne_entity_cleaner/README.md)（推荐搭配，覆盖局内动态实体高压）；[`FIX-06` 三方图补给柜展示模型预裁剪 (`supply_box_fix`)](../../plugins/fixes/supply_box_fix/README.md) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | Linux 通用（含 `.so` + `.autoload` + `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`EXT-07-l4d2_decal_no_edict.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-07-l4d2_decal_no_edict.zip) |
| **Linux 拓展二进制 (`.so` Raw)** | Linux SRCDS (`addons/sourcemod/extensions/`) | [`l4d2_decal_no_edict.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_decal_no_edict/bin/l4d2_decal_no_edict.ext.2.l4d2.so) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自动启用 | [`l4d2_decal_no_edict.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_decal_no_edict/l4d2_decal_no_edict.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`l4d2_decal_no_edict.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_decal_no_edict.games.txt) |
| **C++ 核心源码 (`extension.cpp` Raw)** | 源码审阅或自定义构建 | [`extension.cpp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/l4d2_decal_no_edict/extension.cpp) |

---

## 三、深度原理：为什么大型三方图会在 `LevelInit` 直接炸服？

Source 引擎的网络实体槽位（`edict_t`）硬上限为 **`2048`**，且在读图 `CServerGameDLL::LevelInit -> MapEntity_ParseAllEntities` 阶段存在一个鲜为人知的引擎历史遗漏：

1. **读图是先全量创建，最后才统一 Spawn/释放**：
   - `MapEntity_ParseAllEntities()` 会先遍历整个 BSP 实体表，把所有实体全部调用 `CreateEntityByName() -> CBaseEntity::PostConstructor()` 放进队列，直到整张地图解析完毕才调用 `SpawnHierarchicalList()` 与 `Activate()`。
2. **Valve 给静态灯光开了绿灯，却漏掉了静态贴花**：
   - 反汇编 `server_srv.so` 可见，`CMapEntitySpawner::AddEntity()` 专门为 `CLight`（`light` / `light_spot` / `light_environment`）写了特判：遇到无 `targetname` 的静态灯会当场 `DispatchSpawn()` 并立即调用 `CGlobalEntityList::CleanupDeleteList()` 归还 Edict。
   - **但 `CDecal`（`infodecal`）和 `CProjectedDecal`（`info_projecteddecal`）既没被 `AddEntity()` 特判，也没有在构造函数向 `CBaseEntity::CBaseEntity(bool bServerOnly)` 传 `true`**——于是几百上千个原本只会在 `Activate()` 时写一条静态贴花消息并立刻 `SUB_Remove()` 自删的贴花实体，在整张图读完之前**全部同时霸占 2048 网络 Edict 槽位**！
3. **多人服 `+maxplayers 31` 成为压垮骆驼的最后一根稻草**：
   - 以《切尔诺贝利：第一章》第 4 关 `ch04_pripyat03.bsp` 为例：全图 `2246` 个实体中，`infodecal` 一项就占 **`856` 个**；扣除 `73` 个 `EFL_SERVER_ONLY` 实体与 `158` 盏即时释放的无名灯后，BSP 读图峰值仍高达 **`2015` 个 Edict**。
   - 原版 L4D2（`maxplayers 18`）叠加引擎内置实体约 `2038~2043`，勉强压线进图；而使用 `l4dtoolz` 开启 `+maxplayers 31` 的多人服多永久预留 `+13` 个玩家槽位，总需求达到 **`~2051~2056 > 2048`**，导致解析到实体表末尾的 `func_brush` 时 **100% 必现 `Sys_Error("ED_Alloc: no free edicts")` 炸服**。
   - 此外，此时尚在 `LevelInit` 中途，`OnMapStart` 还未触发，**任何 SourcePawn 实体清理插件（如 [`anne_entity_cleaner`](../../plugins/fixes/anne_entity_cleaner/README.md)）都完全来不及介入**。

---

## 四、本拓展如何零损耗根治？

本拓展在 `server_srv.so` 加载后定位两个实体工厂函数：
- `CEntityFactory<CDecal>::Create(char const*)`（`_ZN14CEntityFactoryI6CDecalE6CreateEPKc`）
- `CEntityFactory<CProjectedDecal>::Create(char const*)`（`_ZN14CEntityFactoryI15CProjectedDecalE6CreateEPKc`）

启动时完成**双重严格校验**（完整比对函数内 45 字节机器码锚点 + 动态验证两条 `call rel32` 目标精确指向 `CBaseEntity::CBaseEntity(bool)` 与 `CBaseEntity::PostConstructor(char const*)`），校验全部通过后，仅将传给 `CBaseEntity::CBaseEntity(bool bServerOnly)` 的 1 字节立即数由 `0x00` 原地改为 `0x01`：

```asm
; 原版 server_srv.so (build 9309)
+0x14: c7 44 24 04 00 00 00 00   movl $0x0, 0x4(%esp)   ; bServerOnly = false -> PostConstructor() 调 AttachEdict() 占 1 个 Edict
; 本拓展原地补丁 (+0x18: 0x00 -> 0x01)
+0x14: c7 44 24 04 01 00 00 00   movl $0x1, 0x4(%esp)   ; bServerOnly = true  -> 设置 EFL_SERVER_ONLY，走非网络实体池 (2048..4095)，0 Edict
```

- **零 Detour / 零钩子开销**：不挂任何函数 Detour，运行期 CPU 额外开销严格为 `0`。
- **可逆可热切**：通过 `l4d2_decal_no_edict 0` 或卸载拓展时自动还原原始字节 `0x00` 并刷新指令缓存。
- **不依赖任何 Stripper 或模式配置**：无论是待机空服被大厅直接预约切图，还是战役/药役/对抗模式过关换图，均统一生效。

---

## 五、真的 0 副作用吗？引擎级逐项审计

针对 `server_srv.so`（L4D2 2.2.4.3 build 9309）中 `CDecal`、`CProjectedDecal` 及引擎相关路径的完整反汇编审计结果如下：

| 审计维度 | 引擎实际行为（已反汇编核验） | 是否有副作用 |
| --- | --- | --- |
| **静态贴花渲染（无 `targetname`）** | `CDecal::Activate()` 调 `StaticDecal()`，经射线拿到**被贴墙面/Brush 目标实体**的 edict，调用 `engine->StaticDecal(...)` 写入静态贴花表后立即 `SUB_Remove()` 自删；`CProjectedDecal::StaticDecal()` 通过 `CRecipientFilter::MakeInitMessage()` 发送 `TE_ProjectedDecal` 后自删。两类全程不访问自身 `this->edict()`。 | **无**（客户端画面 100% 保持原样） |
| **动态触发贴花（带 `targetname`）** | `CGlobalEntityList::FindEntityByName()` 同时遍历网络实体与非网络实体（与 `logic_relay` 完全相同）；I/O 触发 `InputActivate -> TriggerDecal()` 后广播 `TE_BSPDecal` / `TE_ProjectedDecal` 并定时 `SUB_Remove()`，同样全程不访问自身 `this->edict()`。 | **无**（机关触发贴花完全正常） |
| **网络同步 (`SendTable`)** | `CDecal` 与 `CProjectedDecal` 均未定义自身的 `GetServerClass()` / `SendTable`，本就从不作为实体通过快照同步给客户端。 | **无** |
| **非网络实体池容量** | `CBaseEntityList::AddNonNetworkableEntity()` 使用独立的 `2048..4095`（共 2048 槽）空闲链表；实测 `ch04_pripyat03` 读图峰值仅占 `73 + 856 = 929 / 2048`，且 `Activate()` 结束后 856 个静态贴花立刻自删回落至 `73`。 | **无**（余量超过 1100 槽） |
| **Stripper 兼容性** | Stripper 在 `MapEntity_ParseAllEntities` 之前直接修改原始 BSP 文本，完全不受影响。 | **无** |
| **SourceMod 插件兼容性** | `OnEntityCreated` / `OnEntityDestroyed` 对 `EFL_SERVER_ONLY` 实体传入负值实体引用（EntRef），与引擎自带的 57 类 `logic_*` / `point_template` / `env_soundscape` 行为完全一致。唯一理论边界：若存在自定义插件专门按 `classname == "infodecal"` 筛选后直接调用 `RemoveEdict(entity)`（而非 `RemoveEntity(entity)`），需改为标准 `RemoveEntity(entity)`；常见战役/对抗/药役插件均不操作 `infodecal`。 | **常规环境为 0**（仅上述理论特例） |
| **游戏更新安全性** | 启动时校验 45 字节指令锚点及双函数调用目标，若未来引擎二进制布局变动会自动跳过补丁并写日志报错，绝不写错内存。 | **无** |

---

## 六、适用边界与推荐搭配（防实体炸服组合）

需要明确的是，本拓展**只针对贴花实体（`infodecal` / `info_projecteddecal`）在读图 `LevelInit` 阶段的瞬时峰值**：

- **高贴花图收益极大，低/零贴花图几乎无感知**：一张地图的贴花越多（如《切尔诺贝利：第一章》单图 850~990+ 贴花），读图瞬间省下的 Edict 越多；如果地图本身贴花很少，或读图超限来自大量常驻装饰 `prop_*` / 机关实体，本拓展不会删除任何常驻模型或特效。
- **不负责局内动态增长的实体**：进图后因为多特刷怪、尸潮堆积、丢弃武器、装饰光束、插件附加实体等持续上涨导致的**打到中途炸服**，并不属于贴花读图峰值范畴。

因此，**强烈推荐将本拓展与本仓库的 [`FIX-01` 实体压力安全清理器 (`anne_entity_cleaner`)](../../plugins/fixes/anne_entity_cleaner/README.md) 搭配使用**，分别守住“读图瞬间”与“局内高压”两个阶段，最大程度降低实体炸服概率：

| 防护阶段 | 负责组件 | 解决的问题 |
| --- | --- | --- |
| **读图 `LevelInit` 贴花峰值** | **本拓展 `EXT-07` (`l4d2_decal_no_edict`)** | 免除所有 `infodecal` / `info_projecteddecal` 的网络 Edict 占用，解决高贴花三方图切图瞬间直接 `ED_Alloc` 崩服（此时 `OnMapStart` 尚未触发，SP 插件无法介入）。 |
| **读图 `OnMapInit` 补给柜展示模型** *(可选)* | **[`FIX-06` (`supply_box_fix`)](../../plugins/fixes/supply_box_fix/README.md)** | 在分配 Edict 前预裁剪三方图标准补给柜中成百上千个纯视觉展示模型，降低回合重开 `CleanUpMap` 峰值。 |
| **游玩局内动态实体高压** | **[`FIX-01` (`anne_entity_cleaner`)](../../plugins/fixes/anne_entity_cleaner/README.md)** | 局内每 2 秒低开销巡检真实 Edict 占用；达到高水位阈值（默认 `1800 / 2048`）时，在严格保护地图机关与玩家近距物资的前提下，按“装饰光束 → 已死丧尸尸体 → 远距弃枪”渐进回收至目标水位（默认 `1700`），并提供 `sm_anne_entities` 实时查看 Top-20 实体分布，显著降低多特服与大型三方图打到中途的实体炸服风险。 |

---

## 七、真服实测数据（`+maxplayers 31` 实机环境）

测试环境：Linux 生产服（L4D2 `2.2.4.3 build 9309`，`l4dtoolz +maxplayers 31`，安装全套《切尔诺贝利：第一章》VPK，同时加载 `Anne Fixes 1.5.1`、`Anne NextBot`、`Anne Spawn Accel`、`Actions` 等 28 个拓展），分别验证**运行期热加载**与**冷启动 `.autoload` 自动加载**：

| 地图 | BSP 总实体数 | 其中 `infodecal` | 安装前 `LevelInit` 表现 | 安装本拓展后 `peakEdicts` | 进图后常驻 `usedEdicts` | 报错日志 |
| --- | --- | --- | --- | --- | --- | --- |
| **`ch04_pripyat03`** | `2246` | **`856`** | 峰值 `>2048`，**连续 3 次 100% 必崩**（`ED_Alloc: no free edicts`） | **`1203 / 2048`**（直降 ~856 槽！） | **`979 / 2048`** | **0 报错** |
| **`ch02_pripyat01`** | `2204` | **`991`** | 峰值 `~2015 / 2048`（距炸服仅剩 ~33 格余量） | **`1024 / 2048`**（直降 ~991 槽！） | **`778 / 2048`** | **0 报错** |
| **`c2m1_highway`** | 官图 | 常规 | 正常 | **`1128 / 2048`** | **`783 / 2048`** | **0 报错** |

实机控制台验收回显（`ch04_pripyat03` 冷启后 `changelevel`）：

```text
[L4D2 Decal No-Edict] version=1.0.0 errors=0 cvar=1 toggles=2
[L4D2 Decal No-Edict] infodecal(verified=1 patched=1) info_projecteddecal(verified=1 patched=1)
[L4D2 Decal No-Edict] map=ch04_pripyat03 maxClients=31 usedEdicts=979/2048 peakEdicts=1203
```

---

## 八、安装与核验步骤

1. 下载 [`EXT-07-l4d2_decal_no_edict.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-07-l4d2_decal_no_edict.zip)，解压覆盖至服务端 `left4dead2/` 目录（包含 `.so`、`.autoload` 与 `gamedata/l4d2_decal_no_edict.games.txt`）。
2. **重启 SRCDS 进程**（也支持通过 `sm exts load l4d2_decal_no_edict` 热加载，热加载后于下一次换图生效）。
3. 在服务端控制台或 RCON 执行：
   ```text
   sm exts list
   sm_l4d2_decal_no_edict_status
   ```
   确认看到 `L4D2 Decal Edict-Free (1.0.0)`，且 `errors=0`、`infodecal(verified=1 patched=1)`、`info_projecteddecal(verified=1 patched=1)`。
4. *(强烈推荐)* 一并安装 [`FIX-01-anne_entity_cleaner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/FIX-01-anne_entity_cleaner.zip)（[`FIX-01` `anne_entity_cleaner`](../../plugins/fixes/anne_entity_cleaner/README.md)），补齐游玩局内的动态实体水位防护，进一步降低实体炸服概率。

---

## 九、ConVars 与诊断命令

| 名称 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_decal_no_edict` | `1` | 启用 `infodecal` 与 `info_projecteddecal` 工厂 `EFL_SERVER_ONLY` 原地补丁（`0` 实时恢复原始字节 `0x00`，于下次换图起生效） |
| `sm_l4d2_decal_no_edict_status` | *(命令)* | 输出拓展版本、错误计数、两处工厂锚点校验/打补丁状态，以及当前地图实时 `usedEdicts` 与读图以来最高水位 `peakEdicts` |
