# [ANNE-GP-07] 多妹同场 Witch 伤害统计与残血结算 (`witch_damage_announce`)

> 一句话定位：支持多只 Witch 同时在场的独立伤害百分比统计、秒妹/Tank 击杀判定与失败残血播报插件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-07` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/witch_damage_announce`） |
| **当前版本** | `1.3` |
| **作者 / 来源** | Sir, morzlee · 抢救自旧仓 `未分类/` 的 `morzlee` v1.3 多妹增强版（优于单妹版 `witch_announce.sp` v1.2） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-01` 多人 Tank 伤害结算](../tank_damage_announce/README.md) · [`ANNE-GP-37` Boss 固定刷新器](../witch_and_tankifier/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-07-witch_damage_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-07-witch_damage_announce.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`witch_damage_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/witch_damage_announce/witch_damage_announce.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`witch_damage_announce.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/witch_damage_announce/witch_damage_announce.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`witch_damage_announce.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/witch_damage_announce.phrases.txt) |

## 核心功能与解耦设计说明

- **原生支持多 Witch 并发追踪（v1.3 核心升级）**：相比上游 `witch_announce.sp` v1.2 仅用单组全局变量记录单只 Witch，本版通过 `WitchDetail` 结构体数组按实体索引分别记录场上每一只 Witch 的受击账本，完美适配多妹模式（`WitchParty` / `multi_witches` / 倒地刷妹）。
- **完整覆盖击杀、Tank 误杀与生还被抓死场景**：无论是生还者合力秒杀、Tank 拍死 Witch，还是 Witch 抓死/抓倒生还者后逃脱，均会准确输出对应那只 Witch 的剩余血量与各玩家伤害占比。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-07-witch_damage_announce.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-07-witch_damage_announce.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`witch_damage_announce.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/witch_damage_announce/witch_damage_announce.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load witch_damage_announce` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `witch_show_true_damage` | `0` | 伤害计算口径：`0`=按 Witch 实际扣除的生命值百分比统计，`1`=按武器原始溢出伤害输出统计 |
