# [ANNE-GP-47] 全地图解除 CS 武器刷新限制内存补丁 (`allow_cs_weapons`)

> 一句话定位：通过轻量级双层拦截（`CDirectorItemManager::AreCSWeaponsAllowed` 内存补丁 + 武器生成器 `m_bNoCSWeapons` 属性清零），让所有官方图与三方地图的随机武器刷新点均可自然刷出 AWP、Scout、SG552 与 MP5 等 CS 武器。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-47` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/allow_cs_weapons`） |
| **当前版本** | `1.2` |
| **作者 / 来源** | Sir, AnneHappy (东) · Zonemod / Anne 竞技与合作通用补丁 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端内存补丁签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `sourcescramble` 扩展、配套 [`gamedata/l4d2_allow_cs_weapons.txt`](../../../gamedata/l4d2_allow_cs_weapons.txt) |
| **可选联动** | [`ANNE-GP-46` (`melee_in_saferoom`)](../melee_in_saferoom/README.md) · 武器属性平衡与武器限购插件 |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx` 与双端 `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-47-allow_cs_weapons.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-47-allow_cs_weapons.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_allow_cs_weapons.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/allow_cs_weapons/l4d2_allow_cs_weapons.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_allow_cs_weapons.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/allow_cs_weapons/l4d2_allow_cs_weapons.sp) |
| **配套签名 (`gamedata` Raw)** | Linux / Windows 双端 `CDirectorItemManager::AreCSWeaponsAllowed` `MemoryPatch` 配置 | [`l4d2_allow_cs_weapons.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_allow_cs_weapons.txt) |

## 核心功能与解耦架构说明

- **双路径完整放行（导演层 + 实体层）**：
  1. **导演层内存补丁**：加载时利用 `SourceScramble` 对 `CDirectorItemManager::AreCSWeaponsAllowed` 应用字节补丁使其恒返回允许，卸载插件（`OnPluginEnd`）时自动还原原始字节，热插拔干净无残留。
  2. **独立生成器 Spawn 前置清零**：部分地图中的 `weapon_spawn` / `weapon_*_spawn` 带有 `"spawn_without_director" "1"` 与 `"no_cs_weapons" "1"` KeyValue，这类实体在自身 `Spawn()` 内部就已完成武器抽取，早于导演层函数调用。插件通过 `SDKHook_Spawn` 在生成器实体 `Spawn` 前置阶段将 `m_bNoCSWeapons` 置为 `0`，确保全图每一处刷新点都真正支持刷出 CS 武器（包括小刀、MP5、SG552、Scout、AWP）。
- **极简零配置解耦**：安装即生效，卸载即恢复；刷出后的 CS 武器伤害/射速/限领数量可交由其他武器属性与限制插件独立调控。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-47-allow_cs_weapons.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-47-allow_cs_weapons.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 确保服务端已安装 `sourcescramble` 扩展。
   - 将 `l4d2_allow_cs_weapons.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `l4d2_allow_cs_weapons.txt` 放入 `left4dead2/addons/sourcemod/gamedata/`。
3. 重启服务器或执行 `sm plugins load l4d2_allow_cs_weapons`。

## 核心参数与指令（ConVars & Commands）

> 本插件为纯粹的按需挂载型开关补丁，**无任何多余 ConVar 或控制台指令**：加载插件即全图解锁 CS 武器刷新，执行 `sm plugins unload l4d2_allow_cs_weapons` 即刻恢复引擎原生限制。
