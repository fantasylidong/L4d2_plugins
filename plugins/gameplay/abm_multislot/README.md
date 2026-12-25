# [ANNE-GP-39] ABM 5+ 多人生还者扩容与 Bot 接管系统 (`abm_multislot`)

> 一句话定位：经典的一站式 5 人以上合作/对抗多人生还者与特感槽位管理插件，涵盖增删 Bot、闲置接管、复活传送、初始发枪与八人外观分配。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-39` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/abm_multislot`） |
| **当前版本** | `0.1.98` (`0.1.98 Shadowysn`) |
| **作者 / 来源** | Victor "NgBUCKWANGS" Gonzalez, Shadowysn · 社区多人服经典适配 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、配套 [`gamedata/abm.txt`](../../../gamedata/abm.txt) |
| **可选联动** | [`ANNE-GP-40` (`superversus_balance`)](../superversus_balance/README.md)（强烈推荐搭配，用于 5+ 多人服动态缩放 Tank 血量、尸潮与额外医疗包） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `abm.smx` 与双端 `gamedata/abm.txt`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-39-abm_multislot.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-39-abm_multislot.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`abm.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/abm_multislot/abm.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`abm.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/abm_multislot/abm.sp) |
| **配套签名 (`gamedata` Raw)** | Linux / Windows 双端 `SetHumanSpec` / `TakeOverBot` / `RoundRespawn` 等签名（放入 `addons/sourcemod/gamedata/`） | [`abm.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/abm.txt) |

## 核心功能与解耦架构说明

- **5+ 多人生还者与对抗队伍动态伸缩**：支持按 `abm_minplayers`、`abm_extraplayers` 与 `abm_teamlimit` 自动生成并回收第 5 名以上的生还者 Bot，支持玩家中途进服即时接管存活 Bot 或按 `abm_keepdead` 保持阵亡状态防止刷命。
- **开局第 5+ 生还者初始补给发放**：为超出原生 4 人安全屋拾取上限的额外生还者自动配发主武器（`abm_primaryweapon`）、副武器/近战（`abm_secondaryweapon`）、投掷物、医疗物品与临时药剂。
- **全套服管交互菜单 (`!abm`)**：内置可视化管理菜单，一键执行队伍切换、指定接管某个 Bot、复活、更换 8 人角色模型、清空装备、传送以及批量创建/移除 Bot。
- **多人体系选型与解耦提示**：
  - **经典轻量方案**：`ANNE-GP-39` (`abm_multislot`) + [`ANNE-GP-40` (`superversus_balance`)](../superversus_balance/README.md)（后者已剥离生还者接管 SDKCall，仅负责人数关联的 Tank 血量、尸潮与医疗包平衡，二者零冲突）。
  - **Anne 现代模块化八人真身份方案**：若使用 Anne 新版 `join` + [`ANNE-GP-41` (`survivor_identity_select`)](../survivor_identity_select/README.md) + [`ANNE-GP-42` (`survivor_identity_manager`)](../survivor_identity_manager/README.md) 套件，请**不要同时加载** `abm.smx`，以免两套 `SetHumanSpec` / `TakeOverBot` 接管逻辑竞争。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-39-abm_multislot.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-39-abm_multislot.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 将 `abm.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `abm.txt` 放入 `left4dead2/addons/sourcemod/gamedata/`。
3. 首次加载后会自动在 `cfg/sourcemod/abm.cfg` 生成全套参数文件，按需修改后重启或换图生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `abm_minplayers` | `"4"` | 回收多余生还者 Bot 时保留的最小生还者人数下限 |
| `abm_extraplayers` | `"0"` | 每回合开局额外预先生成的生还者 Bot 数量（超过 4 人的增量） |
| `abm_teamlimit` | `"12"` | 单阵营允许加入的最大真人玩家上限 |
| `abm_joinmenu` | `"0"` | 切换阵营/接管菜单开放范围（`0` = 关闭，`1` = 仅管理员，`2` = 全体玩家） |
| `abm_offertakeover` | `"0"` | 阵亡后是否弹出接管闲置存活 Bot 提示（`0` = 关，`1` = 生还，`2` = 特感，`3` = 全部） |
| `abm_keepdead` | `"0"` | 阵亡玩家切队重进是否保持死亡防刷命（`0` = 复活加入，`1` = 保持死亡） |
| `abm_stripkick` | `"0"` | 踢除多余生还者 Bot 前是否先清空其身上物资（`0` = 保留掉落，`1` = 清空） |
| `abm_automodel` | `"1"` | 角色模型池策略（`1` = 启用一代+二代全 8 人模型轮换，`0` = 仅当前地图原生 4 人） |
| `abm_identityfix` | `"0"` | 是否由 ABM 主动按模型修正生还者身份（`0` = 不分配，`1` = 自动分配） |
| `abm_zoey` | `"5"` | Zoey 槽位替换角色索引（`0:Nick 1:Rochelle 2:Coach 3:Ellis 4:Bill 5:Zoey 6:Francis 7:Louis`，规避部分 Linux 服老版 Zoey 崩溃） |
| `abm_tankchunkhp` | `"0"` | 5+ 人模式下每多 1 名生还者为 Tank 增加的固定血量块（`0` = 不接管 Tank 血量） |
| `abm_spawninterval` | `"0"` | 特感小队刷新周期系数（`5 x N` 秒，`0` = 不干预） |
| `abm_unlocksi` | `"0"` | 特感槽位解锁方式（`0` = 关闭，`1` = `left4dhooks`，`2` = VScript Director Options） |
| `abm_autohard` | `"0"` | 非对抗模式自动提升难度策略（`0` = 关闭，`1` = 5 人以上触发，`2` = 1 人以上即触发） |
| `abm_primaryweapon` | `"shotgun_chrome"` | 第 5+ 名生还者开局默认主武器类名 |
| `abm_secondaryweapon` | `"baseball_bat"` | 第 5+ 名生还者开局默认副武器/近战类名（留空给单手枪，填 `pistol` 给双枪） |
| `abm_consumable` / `abm_healitem` / `abm_throwable` | `"adrenaline"` / `""` / `""` | 第 5+ 名生还者开局默认药剂、医疗包与投掷物类名 |
| `abm_loglevel` | `"0"` | 调试日志详细等级（`0` = 关闭，`4` = 最详细） |
| `joingame` / `sm_joingame` / `takeover` | 全体玩家（受 `abm_joinmenu` 控制） | 玩家主动加入生还者队伍或指定接管空闲 Bot |
| `abm` / `abm-menu` | `ADMFLAG_GENERIC` (`b`) | 打开 ABM 综合管理员控制面板 |
| `abm-join` / `abm-takeover` / `abm-respawn` | `ADMFLAG_GENERIC` (`b`) | 管理员强制切换玩家阵营、指派接管 Bot 或原地复活目标 |
| `abm-model` / `abm-strip` / `abm-teleport` | `ADMFLAG_GENERIC` (`b`) | 管理员指定生还者角色模型、剥离槽位武器或传送客户端 |
| `abm-mk` / `abm-rm` / `abm-cycle` / `abm-reset` / `abm-info` | `ADMFLAG_GENERIC` (`b`) | 管理员批量增删 Bot、轮换接管、紧急状态重置与打印客户端诊断快照 |
