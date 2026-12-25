# [ANNE-GP-12] T1 枪械刷新种类轮换与对抗半场镜像 (`weapon_spawn_variety`)

> 一句话定位：使地图 T1 冲锋枪与单发霰弹刷新点在同一武器池内多样化轮换（含 MP5 保留率调节），并严格保证对抗上下半场刷新结果一致。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-12` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/weapon_spawn_variety`） |
| **当前版本** | `1.2-anne1` |
| **作者 / 来源** | Sir, AnneHappy · Anne 定制版（修复随机池武器轮换偏差并支持 MP5 权重调控） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-47` 全图解锁 CS 武器](../allow_cs_weapons/README.md) · [`ANNE-GP-11` 枪械属性修改器](../weapon_attributes/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-12-weapon_spawn_variety.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-12-weapon_spawn_variety.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_weapon_spawn_variety.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_spawn_variety/l4d2_weapon_spawn_variety.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_weapon_spawn_variety.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_spawn_variety/l4d2_weapon_spawn_variety.sp) |

## 核心功能与解耦设计说明

- **告别单调固定 T1 枪点**：在不覆盖地图作者显式锁定的强制武器点前提下，让 `any_smg`（Uzi / 消音 SMG / MP5）与 `tier1_shotgun`（木喷 / 铁喷）刷新点均匀洗牌。
- **对抗上下半场 100% 公平复现**：记录首回合每个刷枪点的随机结果并在下半场精确镜像还原，杜绝因随机出铁喷/木喷差异导致的不公平。
- **MP5 刷出率独立可控**：搭配 `ANNE-GP-47` 解锁 CS 武器后，可通过 `l4d2_spawn_variety_mp5_keep` 精细调节随机池保留 MP5 的概率。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-12-weapon_spawn_variety.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-12-weapon_spawn_variety.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_weapon_spawn_variety.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_spawn_variety/l4d2_weapon_spawn_variety.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_weapon_spawn_variety` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_spawn_variety_mp5_keep` | `1.0` | 随机武器池抽中 MP5 时的保留概率（`1.0`=保持引擎默认概率，`0.0`=全部重抽为 Uzi 或消音 SMG） |
