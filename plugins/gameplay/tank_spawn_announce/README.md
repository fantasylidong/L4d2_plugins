# [ANNE-GP-02] Tank 生成音效与多通道警告提示 (`tank_spawn_announce`)

> 一句话定位：在 Tank 刷新登场时向全服播放标志性警报音效并按指定 UI 通道推送真人/AI Tank 警告提示。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-02` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/tank_spawn_announce`） |
| **当前版本** | `1.0.1.1` |
| **作者 / 来源** | 夜羽真白 (AnneHappy 多语言增强) · Anne 生态原创微插件（支持 7 语种翻译，零第三方扩展依赖） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-01` 多人 Tank 伤害结算](../tank_damage_announce/README.md) · [`ANNE-GP-03` Tank 让克接管](../tankswap/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-02-tank_spawn_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-02-tank_spawn_announce.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_tank_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_spawn_announce/l4d2_tank_announce.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_tank_announce.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_spawn_announce/l4d2_tank_announce.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`l4d2_tank_announce.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_tank_announce.phrases.txt) |

## 核心功能与解耦设计说明

- **单一职责轻量预警**：仅负责 Tank 生成瞬间的全服音效播放与文字告警，不干涉 Tank 血量、刷点或伤害统计，零 `left4dhooks` 依赖。
- **自动区分真人与 AI Tank**：自动检测生成的 Tank 控制者身份，分别以对应翻译短语播报控制者昵称或 AI Tank 提示。
- **四档提示通道自由切换**：支持静默仅播音效、聊天框彩色播报、屏幕Hint提示框或屏幕正中央大字提示。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-02-tank_spawn_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-02-tank_spawn_announce.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_tank_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/tank_spawn_announce/l4d2_tank_announce.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_tank_announce` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_tankannounce_playsound` | `1` | 是否在 Tank 生成时向全体玩家播放警告音效（`ui/pickup_secret01.wav`） |
| `l4d2_tankannounce_messagetype` | `1` | 文字提示位置：`0`=不提示文字，`1`=聊天框提示，`2`=Hint 提示框，`3`=屏幕中央文字 |
