# [ANNE-GP-41] 八人跨代生还者角色选择、互换与管理员喜好系统 (`survivor_identity_select`)

> 一句话定位：面向 Anne 合作/多特服务器的模块化八人生还者选角核心，支持 `!csm` 安全区换角、Bot/真人双向角色互换请求、跨代角色权限管控以及管理员多优先级喜好持久化自动分配。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-41` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/survivor_identity_select`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | DeatChaos25, Mi123456, Merudo, Lux, SilverShot, $atanic $pirit, Easy, DeepSeek, AnneHappy (东) · 模块化重构与 Anne 深度定制 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、`colors`、配套 [`gamedata/All_round_survivor_identity_select.txt`](../../../gamedata/All_round_survivor_identity_select.txt) |
| **可选联动** | [`ANNE-GP-42` (`survivor_identity_manager` 三件套)](../survivor_identity_manager/README.md)（强烈推荐） · `rpg` + `anne_survivor_pref`（持久化读写管理员角色喜好） · `l4d_hats`（换模前后自动隐藏/恢复装饰帽子） · [`ANNE-GP-43..45`](../restart_equipment_manager/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx`、双端 `gamedata` 与中英双语 `translations`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-41-survivor_identity_select.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-41-survivor_identity_select.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`All_round_survivor_identity_select.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_select/All_round_survivor_identity_select.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`All_round_survivor_identity_select.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/survivor_identity_select/All_round_survivor_identity_select.sp) |
| **配套签名 (`gamedata` Raw)** | Linux / Windows 双端 `CTerrorGameRules::GetMissionInfo` 与 `KeyValues::GetInt` 签名 | [`All_round_survivor_identity_select.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/All_round_survivor_identity_select.txt) |
| **翻译文件 (`translations` Raw)** | 角色菜单、互换确认与管理员喜好提示词（放入 `addons/sourcemod/translations/`） | [`All_round_survivor_identity_select.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/All_round_survivor_identity_select.phrases.txt) |

## 核心功能与解耦架构说明

- **彻底告别臃肿单体选人插件的解耦架构**：
  - 早期社区版 `survivor_chat_select (csm)` 将引擎角色索引池篡改、闲置/接管身份修复、最少重复整理、电击器与团灭重开恢复全部耦合在单个文件内，导致过关换图和闲置接管频繁丢动画或错乱装备。
  - 本插件仅专注**“玩家交互选角、占用互换协商与管理员喜好调度”**，通过公共契约 `l4d2_survivor_set.inc` 与周边独立插件软联动：
    1. **与 [`ANNE-GP-42` (`survivor_identity_manager`)](../survivor_identity_manager/README.md) 软联动**：调用 `L4D2_SurvivorSet_GetEffective()` 感知当前地图是否开启一代图二代角色池扩展，并在换角完成后调用 `L4D2_IdentityManager_ReleaseNewChar()` 释放出生期身份锁，确保换角与闲置接管动画 100% 匹配且模型预缓存安全防崩。
    2. **与 `rpg` + `anne_survivor_pref` 软联动**：当检测到 `rpg` 库在线时，`!cpref` 允许管理员按优先级顺序配置最多 8 个偏好生还者角色与自动顶替策略，数据直接落库持久化；按管理员免疫等级（Immunity）与在线时长顺序自动分配，未装 `rpg` 时自动隐藏持久化能力不报错。
    3. **与 `l4d_hats` 软联动**：运行时检测 `LibraryExists("l4d_hats")`，在切换生还者模型与第一人称手臂前后平滑重建帽子挂点，消除换角后帽子悬空或丢失问题。
    4. **配套场景补丁**：推荐同装 [`ANNE-GP-43` 团灭重开装备恢复](../restart_equipment_manager/README.md)、[`ANNE-GP-44` 短暂时刻一代客串隔离](../cameo_isolation/README.md) 与 [`ANNE-GP-45` 一代图终局槽位镜像](../survivor_slot_mirror/README.md)。
- **角色防重与双向互换协议**：开启 `All_round_identity_repeat 1` 禁止重角时，若玩家选中已被占用的角色：目标为 Bot 则弹出确认直接互换身份；目标为真人玩家则向对方发送带冷却保护的互换邀请菜单，同意后双方无损交换 `m_survivorCharacter` 与模型。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-41-survivor_identity_select.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-41-survivor_identity_select.zip)，解压覆盖至服务端 `left4dead2/` 目录，并强烈建议同装 [`ANNE-GP-42-survivor_identity_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-42-survivor_identity_manager.zip)。
2. **手动单文件安装**：
   - 将 `All_round_survivor_identity_select.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `All_round_survivor_identity_select.txt` 放入 `left4dead2/addons/sourcemod/gamedata/`。
   - 将 `All_round_survivor_identity_select.phrases.txt` 放入 `left4dead2/addons/sourcemod/translations/`。
3. 首次启动会自动生成 `cfg/sourcemod/All_round_survivor_identity_select.cfg`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `All_round_survivor_identity_select_enable` | `"1"` (`0 ~ 1`) | 是否允许普通玩家使用 `sm_csm` 自助选择生还者角色（`0` = 禁止，`1` = 允许） |
| `All_round_csm_safearea_only` | `"1"` (`0 ~ 1`) | 是否限制玩家仅能在安全屋/起始安全区内使用 `sm_csm` 换角（`0` = 全图可用，`1` = 仅安全区） |
| `All_round_identity_repeat` | `"1"` (`0 ~ 1`) | 是否禁止生还者直接选择场上已存在的重复角色（`1` = 禁止重复并走互换流程，`0` = 允许克隆同角） |
| `All_round_block_cross_generation` | `"2"` (`0 ~ 2`) | 跨代角色选择限制策略（`0` = 全员允许选跨代角色，`1` = 全员禁止跨代，`2` = 仅指定权限管理员可选跨代角色） |
| `All_round_csm_admin_flags` | `""` | 允许使用 `sm_csm` 的权限标志（留空表示所有玩家可用，填 `z` 等则仅对应管理员可用） |
| `All_round_csm_crossgen_flags` | `"b"` | 当 `All_round_block_cross_generation = 2` 时，允许选择跨代生还者角色的管理员权限位 |
| `All_round_pref_enable` | `"1"` (`0 ~ 1`) | 是否开启管理员多优先级生还者角色偏好自动分配（需配合 `rpg` 库持久化） |
| `All_round_survivor_identity_debug` | `"0"` (`0 ~ 1`) | 是否输出选角、权限判定与互换状态机调试日志 |
| `sm_csm` | 玩家指令（受上表权限控制） | 打开八人生还者角色选择与占用角色互换申请菜单 |
| `sm_csc` | `ADMFLAG_GENERIC` (`b`) | 管理员打开管理面板，强制修改任意在场生还者（真人或 Bot）的角色身份（亦集成至 `!admin` 菜单） |
| `sm_cpref` | `ADMFLAG_GENERIC` (`b`) | 管理员配置自己的多优先级偏好角色排序与自动顶替开关（通过 `rpg` 数据库存储） |
