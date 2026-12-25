# [ANNE-FUN-05] 地图物资彩色光柱标记系统 (`random_beam_item`)

> **一句话定位**：为地图上的枪械、医疗包、药丸/针与投掷物生成醒目的垂直彩色光柱，让高速推进的多特合作服一眼辨识远处物资；Anne 增强版额外加入了**全服 Edict 实体水位安全熔断**与**按玩家个性化分类显隐持久化**。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-05` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/random_beam_item`） |
| **当前版本** | `1.1.1` |
| **作者 / 来源** | Mart · morzlee（Anne Edict 预算熔断、`SendProxy` 按玩家显隐与 `beam_item_prefs` 数据库适配） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无硬性外部扩展依赖 |
| **可选增强** | • `sendproxy` 扩展（Linux）：实现不同玩家看到不同物资光柱开关；缺失时自动降级为全局显示<br>• `ANNE-SRV-01` (`anne_db` / MySQL `beam_item_prefs` 表)：保存玩家个人光柱分类开关 |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + 多语种翻译 + `sql/rpg.sql` 建表脚本，解压至 `left4dead2/` 即可） | [`ANNE-FUN-05-random_beam_item.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-05-random_beam_item.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d_random_beam_item.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/random_beam_item/l4d_random_beam_item.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d_random_beam_item.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/random_beam_item/l4d_random_beam_item.sp) |
| **建表脚本 (`rpg.sql` Raw)** | 含 `beam_item_prefs` 表结构（可选数据库持久化时导入） | [`rpg.sql`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sql/rpg.sql) |

---

## 三、Anne 定制增强说明

1. **Edict 实体上限防炸服熔断 (`l4d_random_beam_item_edict_limit`)**：L4D2 引擎全图网络实体上限为 `2048`（满额即触发 `ED_Alloc: no free edicts` 崩溃）。本版实时监测全服已占用 Edict 数——超过 `1800`（玩家自选额外光柱为 `1900`）时自动停止新建光柱实体，彻底杜绝大型三方图因光柱过多引发的炸服。
2. **玩家个性化光柱菜单 (`!beam`)**：当服务器安装了 `sendproxy` 扩展时，每位玩家可通过 `!beam` 独立勾选自己想看的物资类别（如只看药丸/医疗包，隐藏普通副武器光柱），偏好自动跨图保存。

---

## 四、安装步骤

1. 下载 [`ANNE-FUN-05-random_beam_item.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-05-random_beam_item.zip)，解压覆盖到服务端 `left4dead2/` 目录。
2. 若启用 MySQL 跨服保存偏好，请确保已导入 [`configs/sql/rpg.sql`](../../../configs/sql/rpg.sql) 中的 `beam_item_prefs` 表（无数据库时仍可正常工作）。

---

## 五、指令与参数（Commands & ConVars）

### 1. 玩家与管理员指令

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `!beam` | 全体玩家 | 打开个人物资光柱分类显示开关菜单 |
| `sm_beaminfo` | 管理员 (`z`) | 查看准星指向实体的类名与当前光柱状态 |
| `sm_beamadd` / `sm_beamremove` / `sm_beamremoveall` | 管理员 (`z`) | 为实体添加/移除光柱或清空全图光柱 |
| `sm_beamreload` | 管理员 (`z`) | 重新加载物资光柱颜色与分类配置 |

### 2. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d_random_beam_item_enable` | `1` | 插件总开关（`1`=开启，`0`=关闭） |
| `l4d_random_beam_item_use_glow_color` | `1` | 是否优先继承物品原有的轮廓发光颜色（`1`=是，`0`=随机颜色） |
| `l4d_random_beam_item_min_brightness` | `0.5` | 随机生成光柱颜色时的最低亮度阈值 |
| `l4d_random_beam_item_remove_spawner` | `1` | 当 `*_spawn` 物资点剩余次数归零时是否自动清理空刷点实体以节省 Edict |
| `l4d_random_beam_item_edict_limit` | `1800` | 默认光柱的全局 Edict 安全预算上限（超出后暂停生成新光柱） |
| `l4d_random_beam_item_player_edict_limit` | `1900` | 玩家手动开启隐藏类物品光柱的 Edict 水位上限（`0`=禁止开启默认隐藏类） |
