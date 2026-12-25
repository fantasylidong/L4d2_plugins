# [ANNE-GP-17] 按多特强度动态缩放枪械备弹上限 (`dynamic_ammo`)

> 一句话定位：根据服务器当前特感同屏数量与刷特间隔指数公式自动计算并同步调整各类主武器的后备弹药上限。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-17` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/dynamic_ammo`） |
| **当前版本** | `1.0.1` |
| **作者 / 来源** | morzlee · Anne 原创自研平衡插件（零扩展依赖，动态幂函数自适应备弹） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-AI-17` DirSpawn 导演刷特解锁](../../ai-spawn/dirspawn/README.md) · [`ANNE-GP-18` 安全屋动态医疗包](../saferoom_medkit_dynamic/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-17-dynamic_ammo.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-17-dynamic_ammo.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_dynamic_ammo.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/dynamic_ammo/l4d2_dynamic_ammo.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_dynamic_ammo.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/dynamic_ammo/l4d2_dynamic_ammo.sp) |

## 核心功能与解耦设计说明

- **多特火力续航自动配平**：在 6 特 20 秒、8 特 12 秒、12 特 5 秒等不同高压档位下，原版固定备弹（如步枪 360 发、木喷 72 发）极易打空断粮；本插件依据 $(SI / BaseSI)^\alpha \times (BaseInterval / Interval)^\beta$ 自动平滑放大各类枪械的 `ammo_*_max` 后备弹药容量。
- **三档补弹策略可选**：支持仅上调备弹上限、调高上限同时自动为在场生还者补满新上限，或强制同步当前备弹，且可通过 `sm_da_recalc` 手动触发重算。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-17-dynamic_ammo.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-17-dynamic_ammo.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_dynamic_ammo.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/dynamic_ammo/l4d2_dynamic_ammo.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_dynamic_ammo` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_dynamic_ammo_enable` | `1` | 动态备弹缩放总开关（`1`=开启，`0`=关闭） |
| `l4d2_dynamic_ammo_base_si` | `4` | 作为 1.0x 倍率基准的特感数量（对应 `dirspawn_count`） |
| `l4d2_dynamic_ammo_base_interval` | `35.0` | 作为 1.0x 倍率基准的刷特间隔秒数（对应 `dirspawn_interval`） |
| `l4d2_dynamic_ammo_alpha` | `1.0` | 特感数量项的幂指数权重 |
| `l4d2_dynamic_ammo_beta` | `0.5` | 刷特频率项的幂指数权重 |
| `l4d2_dynamic_ammo_min_mult` | `1.0` | 备弹缩放倍率下限 |
| `l4d2_dynamic_ammo_max_mult` | `6.0` | 备弹缩放倍率上限 |
| `l4d2_dynamic_ammo_refill_mode` | `1` | 重算后处理现有持枪备弹方式：`0`=仅改上限，`1`=补满至新上限，`2`=强制设为目标值 |
| `l4d2_dynamic_ammo_allow_m60` | `0` | 是否同时对 M60 机枪处理备弹缩放 |
| `sm_da_recalc` | `(管理员指令)` | 立即按当前刷特参数重新计算并应用全服枪械备弹上限 |
