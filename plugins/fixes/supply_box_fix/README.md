# [ANNE-FIX-07] 三方图补给柜过量展示模型预裁剪修复 (`supply_box_fix`)

> 一句话定位：利用 SourceMod 1.12 原生 `EntityLump` 在地图 `CreateEdict` 分配实体前，预先将三方图标准补给柜（Footlocker）内成百上千个纯视觉陈列模型裁剪至每组最多 5 个，从根源消除回合重开 `CleanUpMap` 峰值 `ED_Alloc: no free edicts` 崩溃。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-07` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/supply_box_fix`） |
| **插件文件名** | `l4d2_supply_box_fix.sp` → `l4d2_supply_box_fix.smx` |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | Anne (`morzlee`) · 原创自研 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0`（需内置 `EntityLump`） |
| **必需依赖** | SourceMod 1.12 内置 `entitylump`（无外部扩展或 GameData 依赖） |
| **关联推荐** | [`ANNE-FIX-01` Anne 实体压力安全清理器](../anne_entity_cleaner/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录） | [`ANNE-FIX-07-supply_box_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-07-supply_box_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_supply_box_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/supply_box_fix/l4d2_supply_box_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_supply_box_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/supply_box_fix/l4d2_supply_box_fix.sp) |

## 核心功能与 Anne 增强说明

1. **为什么必须在 `OnMapInit` 阶段操作 `EntityLump`？**
   - 许多大型三方战役图（如带大量开箱物资柜的地图）会在每个补给柜模板 `ptemplate_{pipebomb,molotov,adrenaline,pills}-<N>` 中堆叠十几个甚至数十个纯装饰用的 `prop_dynamic_override` 模型。
   - 若等到 `OnMapStart` 或 `OnEntityCreated` 再用 `AcceptEntityInput("Kill")` 删除，在回合重开 `CleanUpMap` 批量并发创建地图实体的瞬间峰值早已冲破 2048 Edict 上限导致崩服。本插件直接在 `OnMapInit` 解析并擦除 `EntityLump` 条目，使多余展示模型**从头到尾根本不会被分配 Edict**！
2. **零副作用精准识别**：
   - 严格校验 `point_template` 名称规范（`ptemplate_<supply>-<正整数>`）及其 `Template01..16` 引用关系，并核对 `prop_dynamic_override` 的模型路径必须精确等于对应投掷物/药品世界模型。
   - **只裁剪纯视觉展示模型，每组仍保留最多 `5` 个展示模型维持柜内饱满观感，完全不影响玩家实际可拾取的真实补给数量与地图 Stripper 过滤规则**。

## 安装方法

1. 下载 [`ANNE-FIX-07-supply_box_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-07-supply_box_fix.zip) 解压至 `left4dead2/`（或将 `l4d2_supply_box_fix.smx` 放入 `addons/sourcemod/plugins/`）。
2. 加载插件后**需切换一次地图（`changelevel`）**以触发 `OnMapInit` 生效（仅重启当前回合不会重新解析地图 Lump）。

## 核心参数与指令（ConVars & Commands）

| 指令 | 执行位置 | 说明 |
| --- | --- | --- |
| `sm_supply_box_fix_status` | 服务端控制台 (`rcon`) | 查看当前地图是否已执行 `EntityLump` 裁剪、实际移除的冗余展示模型数量（`removed`）、保留数量（`kept`）及单组上限（`limit=5`） |
