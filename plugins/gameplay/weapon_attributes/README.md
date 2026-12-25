# [ANNE-GP-11] 全枪械底层属性动态修改器 (`weapon_attributes`)

> 一句话定位：在服务端动态修改与查询所有枪械的单发伤害、弹匣容量、射速、散射、穿透、换弹耗时与Tank伤害倍率，并提供跨插件 Native 接口。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-11` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/weapon_attributes`） |
| **当前版本** | `3.1.1` |
| **作者 / 来源** | Jahze, A1m`, Forgetest (Anne 维护版) · Anne 武器平衡基座版（修复属性复位边界并向统计/石头补偿插件提供标准 Native） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData 签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dhooks`、`left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-10` 武器数量限制](../weapon_limits/README.md) · [`ANNE-GP-47` 全图解锁 CS 武器](../allow_cs_weapons/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-11-weapon_attributes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-11-weapon_attributes.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_weapon_attributes.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_attributes/l4d2_weapon_attributes.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_weapon_attributes.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_attributes/l4d2_weapon_attributes.sp) |
| **配套签名文件 (`gamedata` Raw)** | 必装，放入 `addons/sourcemod/gamedata/` | [`l4d2_weapon_attributes.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_weapon_attributes.txt) |
| **公共开发头文件 (`.inc` Raw)** | 供联动插件调用 Native / Forward | [`l4d2_weapon_attributes.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_weapon_attributes.inc) |

## 核心功能与解耦设计说明

- **零 VPK 客户端补丁改枪**：直接在服务端内存层实时读写 `CCSWeaponInfo` / `CTerrorGun` 武器属性表（`damage`、`bullets`、`clipsize`、`cycletime`、`reloadduration`、`spreadpershot`、`maxspread`、`penetrationnumlayers`、`tankdamagemult` 等），玩家无需安装任何 Mod 即可体验自定义枪械平衡档位。
- **模式切换一键无残留复位**：通过 `sm_weapon_attributes_reset` 可在切换武器配置档位（如 AnneHappy / ZoneMod / AnnePlus）时将所有被改动的枪械参数一键还原为引擎初始值。
- **公开 `l4d2_weapon_attributes.inc` 接口**：供枪械平衡统计、投石伤害结算等外部插件直接查询当前生效的武器面板数值。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-11-weapon_attributes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-11-weapon_attributes.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_weapon_attributes.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_attributes/l4d2_weapon_attributes.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_weapon_attributes` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `sm_weapon` | `(服务端指令)` | 修改指定武器属性：`sm_weapon <武器简称> <属性名> <数值>`（如 `sm_weapon smg damage 22`） |
| `sm_weapon_attributes_reset` | `(服务端指令)` | 将所有已被修改过的枪械属性立即恢复为游戏原版默认值 |
| `sm_weaponstats` | `(客户端指令)` | 玩家在聊天框输入 `!weaponstats` 或控制台查看当前手持武器的各项生效属性 |
| `sm_weapon_attributes` | `(客户端指令)` | `sm_weaponstats` 的同义查询指令（可附带武器名查询指定枪械） |
