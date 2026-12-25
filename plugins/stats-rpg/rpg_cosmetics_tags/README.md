# [ANNE-STA-04] 自定义称号与外观快捷桥接模块 (`rpg_cosmetics_tags`)

> 一句话定位：从 `rpg.sp` 拆出的独立 `!setch` / `!unsetch` / `!applytags` / `!cosmetics` 自定义聊天称号与外观菜单桥接器，不装 `anne_rpg` 也能单独配合 `hextags_lite` / `l4d_hats` 使用。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-04` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/rpg_cosmetics_tags`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创解耦模块 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `clientprefs`（SourceMod 官方自带本地 Cookie 存储） |
| **可选桥接对象** | [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md) 或 [`ANNE-STA-07` (`hextags`)](../hextags/README.md) · [`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md) · `l4d_hats` · [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压至 `left4dead2/` 目录即可） | [`ANNE-STA-04-rpg_cosmetics_tags.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-04-rpg_cosmetics_tags.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`rpg_cosmetics_tags.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/rpg_cosmetics_tags/rpg_cosmetics_tags.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`rpg_cosmetics_tags.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/rpg_cosmetics_tags/rpg_cosmetics_tags.sp) |

## 核心功能与解耦说明

- **无需完整 RPG 也能玩自定义称号**：许多装载了 [`shop_weapons_lite`](../shop_weapons_lite/README.md) 或纯净对抗模式的服主希望为高积分玩家开放 `!setch` 自定义称号和 `!cosmetics` 外观聚合菜单，但不想加载 4,300 行的 `anne_rpg`。本模块把自定义称号校验（UTF-8 安全截断、控制字符过滤、外层引号剥离、积分门槛校验）与外观菜单完全独立出来。
- **双模持久化（无 MySQL 自动走 Cookie，有 MySQL 自动跨服同步）**：
  - 默认通过 SourceMod `clientprefs` 本地保存自定义称号，零数据库配置即可持久化；
  - 若 `databases.cfg` 中配置了 `"rpg"` 库且 `rpg_tags_sync_db 1`，则通过 `anne_db` 异步安全连接（带代数计数器防重入重连保护）自动读写 `RPG.CHATTAG` 字段，与全服数据库保持一致。
- **无冲突共存**：注册 `rpg_cosmetics_tags` 库名，即使与 `anne_rpg` 同时加载也不会产生重复指令响应。

## 安装方法

1. 确保服务器已安装 [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md) 或 [`ANNE-STA-07` (`hextags`)](../hextags/README.md) 以渲染聊天和计分板称号。
2. 下载 [`ANNE-STA-04-rpg_cosmetics_tags.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-04-rpg_cosmetics_tags.zip) 解压至 `left4dead2/`，执行 `sm plugins load rpg_cosmetics_tags`。

## 核心参数与指令（ConVars & Commands）

### 玩家指令
| 指令 | 说明 |
| --- | --- |
| `!setch "称号内容"` | 设置并立即佩戴自定义聊天与计分板称号 |
| `!unsetch` | 清除自定义称号并恢复 `hextags` 默认段位/身份称号 |
| `!applytags` | 重新应用已保存的自定义称号 |
| `!cosmetics` / `!waiguan` | 打开称号、帽子（`!hats`）与外观一站式快捷菜单 |

### 配置参数（ConVars）
| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `rpg_tags_enable` | `1` | 是否启用自定义称号指令（`0`=关闭，`1`=开启） |
| `rpg_tags_min_score` | `500000` | 允许设置自定义称号的 `l4d_stats` 最低总积分（`0`=全民免费；未装 `l4d_stats` 或管理员自动豁免） |
| `rpg_tags_max_bytes` | `24` | 自定义称号最大 UTF-8 字节长度（24 字节约 8 个汉字） |
| `rpg_tags_sync_db` | `1` | 当存在 `"rpg"` 数据库配置时是否同步读写 `RPG.CHATTAG` 列 |
| `rpg_tags_tag_color` | `"{green}"` | 聊天框 `<称号>` 前缀颜色标签 |
| `rpg_tags_name_color` | `"{lightgreen}"` | 佩戴自定义称号时的玩家名字颜色 |
| `rpg_tags_chat_color` | `"{teamcolor}"` | 佩戴自定义称号时的聊天文字颜色 |
