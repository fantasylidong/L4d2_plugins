# [ANNE-GP-16] 全物资互递交换与 Bot 自动捡递补给 (`gear_transfer`)

> 一句话定位：允许生还者之间自由传递、索取或互换急救包、电击器、投掷物、弹药包与药丸，并支持生还者 Bot 自动沿途捡物递给真人队友。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-16` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/gear_transfer`） |
| **当前版本** | `2.36` |
| **作者 / 来源** | SilverShot (Anne 维护版) · Anne 战役/多特服适配版（清理 A2S_RULES 冗余通知标志，含 12 语种完整翻译） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-13` 拾取切枪偏好](../pickup_changes/README.md) · [`ANNE-FIX` 药丸传递判定修复](../../fixes/) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-16-gear_transfer.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-16-gear_transfer.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d_gear_transfer.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/gear_transfer/l4d_gear_transfer.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d_gear_transfer.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/gear_transfer/l4d_gear_transfer.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`gear_transfer.new.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/gear_transfer.new.phrases.txt) |

## 核心功能与解耦设计说明

- **打破原版仅限递药丸的限制**：真人玩家之间可通过右键推击或装弹键（`R`）直接把急救包、电击器、胆汁、火瓶、土制炸弹、高爆/燃烧弹药包递给空槽队友或互相交换。
- **生还者 AI Bot 化身智能后勤**：AI Bot 会自动拾取路边闲置投掷物/药丸并在贴近真人玩家（或仅当队友黑白濒死时，由 `l4d_gear_transfer_dying` 控制）主动递交补给。
- **纯 SourcePawn 跨平台零签名依赖**：不依赖任何易随游戏更新失效的私有 GameData，Linux / Windows 开箱即用。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-16-gear_transfer.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-16-gear_transfer.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d_gear_transfer.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/gear_transfer/l4d_gear_transfer.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d_gear_transfer` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d_gear_transfer_allow` | `1` | 插件总开关（`1`=启用，`0`=禁用；生成 `cfg/sourcemod/l4d_gear_transfer.cfg`） |
| `l4d_gear_transfer_method` | `3` | 真人传递触发按键：`0`=关闭，`1`=仅右键推击，`2`=仅装弹键 `R`，`3`=两者皆可 |
| `l4d_gear_transfer_dist_give` | `150.0` | 传递物资与 Bot 自动递物的最大有效距离 |
| `l4d_gear_transfer_dist_grab` | `150.0` | AI Bot 自动搜索并拾取路边物资的半径距离 |
| `l4d_gear_transfer_dying` | `0` | 限制 Bot 仅在目标真人处于黑白状态时自动递物（`0`=不限，`1`=仅医疗包，`2`=仅药/针，`3`=全部） |
| `l4d_gear_transfer_idle` | `0` | 是否允许与闲置（AFK）状态的生还者交接物资（`0`=否，`1`=是） |
| `l4d_gear_transfer_notify` | `1` | 物资交接聊天/提示框通知范围（`0`=关闭，`1`=全体可见，`4`=仅交接双方可见） |
| `l4d_gear_transfer_sounds` | `1` | 传递成功时是否向交接双方播放提示音效 |
