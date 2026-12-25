# [ANNE-STA-07] HexTags 完整版多维度聊天称号系统 (`hextags`)

> 一句话定位：基于 `Chat-Processor` 的完整版 HexTags 称号插件（Anne 二改接入 `l4d_stats` `#积分` 段位选择器），支持嵌套条件选择器、GeoIP 国家变量、Steam 组判断与管理员匿名开关。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-07` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/hextags`） |
| **当前版本** | `1.4.2-anne` |
| **作者 / 来源** | `Hexah`, 东 (`fantasylidong` 接入 `l4d_stats` 积分段位) · 社区插件定制 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | [`ANNE-STA-05` (`chat_processor`)](../chat_processor/README.md)、`clientprefs`、`geoip` |
| **可选依赖** | `SteamWorks`（用于 Steam 群组成员选择器）、[`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md) |
| **互斥提示** | 与轻量版 [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md) 互斥，**二者只能启用一个** |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `hextags.smx`、脱敏配置模板 `hextags.cfg.example`、多语言翻译与 `.inc`） | [`ANNE-STA-07-hextags.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-07-hextags.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`hextags.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/hextags/hextags.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`hextags.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/hextags/hextags.sp) |
| **配置模板 (`.cfg.example` Raw)** | 复制重命名为 `addons/sourcemod/configs/hextags.cfg` | [`hextags.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/hextags.cfg.example) |

## 核心功能与定制说明

- **Anne 积分段位深度适配**：在原版 HexTags 基础上扩展了 `#<分数>` 选择器（如 `#100000`、`#500000`、`#900000`）与 `{score}` 占位符，自动读取 `l4d_stats` 玩家总积分分配江湖段位称号。
- **高级多维选择器**：保留原版多层嵌套子选择器、GeoIP `{country}` 国家代码、`SteamWorks` Steam 群组身份校验、第三方插件 `HexTags_AddCustomSelector` 动态注册以及管理员 `sm_anonymous` 隐身模式。
- **选装对比**：若不需要 GeoIP / Steam 组 / 嵌套选择器，建议优先使用免 `chat-processor` 的 [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md)。

## 安装方法

1. 先安装并启用前置插件 [`ANNE-STA-05` (`chat_processor`)](../chat_processor/README.md)。
2. 下载 [`ANNE-STA-07-hextags.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-07-hextags.zip) 解压覆盖至 `left4dead2/` 目录。
3. 将 `addons/sourcemod/configs/hextags.cfg.example` 复制为 `addons/sourcemod/configs/hextags.cfg` 并按需编辑。
4. 执行 `sm plugins load hextags`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `sm_hextags_enable_tagslist` | `1` | 是否允许玩家通过 `!ch` / `!tagslist` 打开多称号切换菜单 |
| `sm_hextags_roundend` | `0` | 是否在每回合结束时自动重新解析全体玩家称号 |
| `!ch` / `!chenghao` / `!tagslist` | 所有玩家 | 打开个人已解锁的多称号选择菜单 |
| `sm_reloadtags` / `!cz` | 管理员 / 控制台 | 重新加载 `configs/hextags.cfg` 配置 |
| `sm_toggletags` | 通用管理员 (`b`) | 切换个人称号可见性 |
| `sm_anonymous` | 通用管理员 (`b`) | 切换管理员匿名模式（隐藏管理员专属称号，伪装为普通玩家段位） |
