# [ANNE-STA-12] 浮动伤害数字 HUD 显示 (`damage_show`)

> 一句话定位：支持屏幕自定义样式的个人实时伤害跳字反馈插件，采用按需挂载伤害监听（全服无人开启时 0 Hook 开销）与 MySQL + Cookie 双保险设置保存。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-12` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/damage_show`） |
| **当前版本** | `2.5` |
| **作者 / 来源** | `Loqi`, `morzlee` · 性能优化与双端存储重构 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `clientprefs`（SourceMod 内置） |
| **可选联动** | [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md)（MySQL 跨服同步偏好，未配置数据库时自动退回本地 `clientprefs` Cookie） · [`ANNE-STA-03` (`anne_rpg`)](../anne_rpg/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、多语言翻译与数据库配置示例） | [`ANNE-STA-12-damage_show.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-12-damage_show.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`l4d2_damage_show.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/damage_show/l4d2_damage_show.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_damage_show.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/damage_show/l4d2_damage_show.sp) |

## 核心功能说明

- **按需动态挂卸（On-Demand Hook）**：只有当服内至少有一名在线玩家开启了伤害数字显示时才会激活伤害事件计算；竞技模式或全员关闭时零运行时负担。
- **MySQL 优先 + Cookie 兜底持久化**：有数据库时跨服漫游个人显示位置、字体大小与累加模式设置；无数据库时无缝回退至 `clientprefs` 本地保存。
- **权限门控可配**：支持通过 `sm_dmg_allowed_flags` 控制向全体玩家开放或仅向特定权限组开放。

## 安装方法

1. 下载 [`ANNE-STA-12-damage_show.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-12-damage_show.zip) 解压覆盖至 `left4dead2/` 目录。
2. 执行 `sm plugins load l4d2_damage_show`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `sm_dmg_allowed_flags` | `""` | 允许使用伤害数字 HUD 的管理员标志（留空 `""` = 对全体玩家免费开放） |
| `!dmgmenu` / `sm_dmgmenu` | 所有玩家 | 打开个人伤害跳字开关、显示位置、颜色与合并模式设置菜单 |
| `sm_dmgdbstat` / `sm_dmgdbprobe` | Root 管理员 (`z`) | 查看伤害 HUD 数据库连接状态与跨服存储诊断信息 |
| `sm_dmgcookie` / `sm_dmgforcesavecookie` | Root 管理员 (`z`) | 查看或强制刷写当前在线玩家的 Cookie 备份 |
