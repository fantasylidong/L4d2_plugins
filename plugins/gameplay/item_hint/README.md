# [ANNE-GP-14] 物资发光标记与特感/位置战术标点 (`item_hint`)

> 一句话定位：使用语音菜单「看(Look)」准星对准地上物资、地图点位或特感时，自动触发高亮轮廓、屏幕导师图标与聊天距离播报（类似喋血复仇 Ping 标点）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-14` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/item_hint`） |
| **当前版本** | `2.0.1` |
| **作者 / 来源** | BHaType, fdxx, HarryPotter, 东 (Anne 适配) · Anne 统一维护版（消除旧仓 `l4d2_item_hint_neko.sp` 分支分裂，软兼容有无 `l4d_stats` 环境） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData 签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-15` 出门药丸路程播报](../pill_hint/README.md) · [`ANNE-STA-01` 积分排行系统](../../stats-rpg/)（可选软联动） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-14-item_hint.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-14-item_hint.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_item_hint.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/item_hint/l4d2_item_hint.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_item_hint.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/item_hint/l4d2_item_hint.sp) |
| **配套签名文件 (`gamedata` Raw)** | 必装，放入 `addons/sourcemod/gamedata/` | [`l4d2_item_hint.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_item_hint.txt) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`l4d2_item_hint.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_item_hint.phrases.txt) |

## 核心功能与解耦设计说明

- **三合一战术 Ping 系统**：集成了**地上武器/医疗物资高亮标记**、**远距离地形战术光圈标点（Spot Marker）**以及**特感/Tank/Witch 红色警戒高亮标记（Infected Marker）**。
- **统一合并 Neko 无积分版分支**：旧仓曾因 `l4dstats` 依赖拆出两份源码，本 `2.0.1` 版通过 `#undef REQUIRE_PLUGIN` 与 `LibraryExists("l4d_stats")` 动态探测，单份 `.smx` 同时通吃纯净服与积分服。
- **防残留修复**：包含生还者模型/发光轮廓生命周期清理修复，避免被标记特感死亡或切队后残留异常光圈。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-14-item_hint.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-14-item_hint.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_item_hint.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/item_hint/l4d2_item_hint.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_item_hint` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_item_hint_cooldown_time` | `1.0` | 玩家连续使用物资标记的冷却间隔（秒） |
| `l4d2_item_hint_use_range` | `150` | 准星识别并标记地上物资的最大距离 |
| `l4d2_item_hint_glow_timer` | `30.0` | 被标记物资的发光轮廓持续时长（秒） |
| `l4d2_item_hint_glow_range` | `800` | 队友可见被标记物资发光轮廓的最大距离 |
| `l4d2_item_hint_glow_color` | `0 255 255` | 物资高亮轮廓 RGB 颜色（置空则关闭轮廓发光） |
| `l4d2_item_instructorhint_enable` | `1` | 是否在被标记物资上方悬浮生成游戏内导师图标提示 |
| `l4d2_spot_marker_cooldown_time` | `2.5` | 空地位置战术标点（Spot Marker）冷却时间（秒） |
| `l4d2_spot_marker_use_range` | `1800` | 空地位置战术标点的最大射线距离 |
| `l4d2_spot_marker_duration` | `15.0` | 空地战术标点光圈持续时间（秒） |
