# [ANNE-GP-13] 拾取切枪偏好记忆与倒地交互限制 (`pickup_changes`)

> 一句话定位：控制捡枪/接药时是否自动切出新物品（支持玩家个人 Cookie / RPG 偏好持久化），并可配置倒地吃酸/吃拳/吃石时打断捡物读条。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-13` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/pickup_changes`） |
| **当前版本** | `4.5` |
| **作者 / 来源** | Sir, Forgetest, A1m`, AnneHappy · Anne 深度二改版（新增 `!primary` / `!secondary` 持久化与无 RPG 库自动回退 Cookie） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData 签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dhooks`、`left4dhooks (dhooks)`、`sourcescramble`、`clientprefs` |
| **可选联动 / 配套模块** | [`ANNE-STA-03` RPG 商店核心](../../stats-rpg/anne_rpg/README.md)（可选软联动，未装时自动走本地 Cookie） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-13-pickup_changes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-13-pickup_changes.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_pickup.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/pickup_changes/l4d2_pickup.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_pickup.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/pickup_changes/l4d2_pickup.sp) |
| **配套签名文件 (`gamedata` Raw)** | 必装，放入 `addons/sourcemod/gamedata/` | [`l4d2_pickup.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_pickup.txt) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`l4d2_pickup.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_pickup.phrases.txt) |

## 核心功能与解耦设计说明

- **防吞刀/防接药切枪暴毙**：解决激烈交战中队友递药丸或路过捡近战时强制切出导致无法开枪推怪的痛点，玩家可通过 `!primary` 与 `!secondary` 独立设置主/副武器拾取切枪习惯。
- **双层持久化彻底解耦**：通过 `#undef REQUIRE_PLUGIN` 软对接 `rpg`；装有 RPG 数据库时跨服同步玩家切枪偏好，未安装 RPG 时自动无缝降级至 SourceMod 原生 `clientprefs` (SQLite Cookie) 存储。
- **倒地拾取反滥用控制**：基于 `SourceScramble` 内存补丁与 `pickup_incap_flags` 位掩码，精确控制倒地玩家受到酸液、Tank 拳击或石头打击时中断拾取。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-13-pickup_changes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-13-pickup_changes.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_pickup.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/pickup_changes/l4d2_pickup.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_pickup` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `pickup_switch_flags` | `0` | 服务器默认自动切枪位掩码（`1`=拾取副武器默认切出，`2`=接过队友递药永不自动切出，`4`=拾取主武器默认切出；可相加） |
| `pickup_incap_flags` | `7` | 打断倒地生还者捡物读条的伤害类型掩码（`1`=Spitter 酸液，`2`=Tank 拳击，`4`=Tank 石头；`7`=全部打断） |
| `sm_primary` | `(客户端指令)` | 玩家个人开关：拾取主武器时是否自动切换到主武器（`!primary`） |
| `sm_secondary` | `(客户端指令)` | 玩家个人开关：拾取副武器/近战时是否自动切换到副武器（`!secondary`） |
