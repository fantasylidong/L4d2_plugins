# [ANNE-GP-10] 战役安全屋与全局武器拾取数量限制 (`weapon_limits`)

> 一句话定位：按单把或武器组精确限制全队可持有的枪械/近战/特殊武器数量，新增战役服开局安全屋限枪开关支持。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-10` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/weapon_limits`） |
| **当前版本** | `2.2.2` |
| **作者 / 来源** | CanadaRox, Stabby, Forgetest, A1m`, robex, 东 · 旧仓最新定制版（`4108e6e` 专门扩展支持战役多特服开局/安全屋武器上限控制） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData 签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-11` 枪械属性修改器](../weapon_attributes/README.md) · [`ANNE-GP-12` T1 武器刷新多样性](../weapon_spawn_variety/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-10-weapon_limits.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-10-weapon_limits.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_weapon_limits.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_limits/l4d_weapon_limits.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d_weapon_limits.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_limits/l4d_weapon_limits.sp) |
| **配套签名文件 (`gamedata` Raw)** | 必装，放入 `addons/sourcemod/gamedata/` | [`l4d_wlimits.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d_wlimits.txt) |

## 核心功能与解耦设计说明

- **战役与对抗通用的武器组限额**：通过 `l4d_wlimits_add` 可对任意单把武器或武器组合（例如限制全队最多 1 把狙击枪、最多 2 把近战、禁止捡起榴弹发射器等）设置持有上限与备弹给予规则。
- **新增 `l4d_wlimits_enable` 动态开关与战役安全屋适配**：在传统对抗 Confogl 规则基础上，支持在普通多特战役服通过 ConVar 随时启停武器数量管控，自动在安全屋及途中拾取时拦截超额换枪。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-10-weapon_limits.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-10-weapon_limits.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d_weapon_limits.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/weapon_limits/l4d_weapon_limits.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d_weapon_limits` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d_wlimits_enable` | `0` | 武器拾取限制总开关（`1`=开启限制，`0`=关闭限制；生成 `cfg/sourcemod/l4d_weapon_limit.cfg`） |
| `l4d_wlimits_add` | `(服务端指令)` | 添加一条武器组限制：`l4d_wlimits_add <最大持有数> <给弹药1/0> <武器名1> [武器名2 ...]` |
| `l4d_wlimits_lock` | `(服务端指令)` | 锁定并立即应用已注册的所有武器限制规则 |
| `l4d_wlimits_unlock` | `(服务端指令)` | 解锁规则列表以便重新调整或追加配置 |
| `l4d_wlimits_clear` | `(服务端指令)` | 清空当前所有已注册的武器数量限制规则 |
