# [ANNE-STA-19] 配置驱动服务器玩法与模式引导菜单 (`mode_guide_menu`)

> 一句话定位：原 `new_player_guide.sp` 通用化升级版，为同时提供“单人训练 / 多特合作 / 药役对抗”的综合服务器提供清晰的分级玩法引导菜单与未选模式防误出安全门保护。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-19` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/mode_guide_menu`） |
| **当前版本** | `2.2.1` |
| **作者 / 来源** | `morzlee` · 原创自研（已移除私服专属条目并升级为 KeyValues 配置驱动） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `clientprefs`（SourceMod 内置） |
| **可选软依赖 (`#undef REQUIRE_PLUGIN`)** | `left4dhooks`（首关判断与未选模式安全屋回拉）、`confoglcompmod`（执行 `sm_match` 与检测模式就绪状态）、[`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md)（按玩家游玩时长自动停止弹窗）、[`ANNE-STA-03` (`anne_rpg`)](../anne_rpg/README.md)（跨服保存免打扰开关，未装时自动回退本地 Cookie） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `new_player_guide.smx`、自定义菜单模板 `mode_guide_menu.cfg.example` 与 6 语种翻译） | [`ANNE-STA-19-mode_guide_menu.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-19-mode_guide_menu.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`new_player_guide.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/mode_guide_menu/new_player_guide.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`new_player_guide.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/mode_guide_menu/new_player_guide.sp) |
| **自定义菜单模板 (`.cfg.example` Raw)** | 复制重命名为 `addons/sourcemod/configs/mode_guide_menu.cfg` 自定义本服模式列表 | [`mode_guide_menu.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/mode_guide_menu/mode_guide_menu.cfg.example) |

## 核心功能与通用化设计

- **KeyValues 零重编自由定制菜单**：
  - 默认内置标准 Anne 单人/多特难度分级与 ZoneMod/NextMod/Acemod `1v1~4v4` 对抗预设（已清理私服内部测试配置项）；
  - 服主只需将 `mode_guide_menu.cfg.example` 复制为 `addons/sourcemod/configs/mode_guide_menu.cfg` 并执行 `sm_guide_reload`，即可完全自定义分类标题与模式配置名，甚至通过 `sm_anne_mode_guide_cmd` 将触发命令从 `sm_match` 改为本服任意切模式指令！
- **空服防裸跑保护**：当服务器安装了 `confoglcompmod` 且当前尚未加载任何 `MatchMode` 时，生还者试图推门离开安全区会被温和传回安全屋出生点并弹出模式选择菜单，彻底杜绝新手在未加载多特/对抗配置前直接原版裸跑。
- **老玩家智能免打扰**：对接 `l4d_stats` 时，玩家本服时长超过 `sm_anne_mode_guide_permanent_disable_minutes`（默认 10 小时）即可在菜单一键永久关闭自动弹窗，超过 `sm_anne_mode_guide_server_stop_minutes`（默认 30 小时）自动静默不打扰；即使服务器未安装 `anne_rpg` 数据库，免打扰开关也会自动通过 `clientprefs` 本地保存。

## 安装方法

1. 下载 [`ANNE-STA-19-mode_guide_menu.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-19-mode_guide_menu.zip) 解压覆盖至 `left4dead2/` 目录。
2. *(可选)* 将 `addons/sourcemod/configs/mode_guide_menu.cfg.example` 复制为 `addons/sourcemod/configs/mode_guide_menu.cfg`，按本服实际拥有的 `cfgogl` 模式名称编辑条目。
3. 执行 `sm plugins load new_player_guide`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `!guide` / `!modes` / `!modeguide` | 所有玩家 | 随时手动打开服务器玩法与模式选择菜单 |
| `sm_guide_reload` | 配置管理员 (`i`) | 热重载 `configs/mode_guide_menu.cfg` 自定义菜单配置 |
| `sm_anne_mode_guide_enable` | `1` | 是否开启进服自动引导弹窗与未选模式安全屋拦截 |
| `sm_anne_mode_guide_config` | `"configs/mode_guide_menu.cfg"` | 自定义模式菜单 KeyValues 配置文件相对路径 |
| `sm_anne_mode_guide_cmd` | `"sm_match"` | 玩家点选菜单项后执行的模式加载命令前缀 |
| `sm_anne_mode_guide_suppress_mode_loaded` | `1` | 当服务器已加载好比赛模式时是否跳过自动弹窗 |
| `sm_anne_mode_guide_permanent_disable_minutes` | `600` | 解锁“永久关闭进服提示”按钮所需的本服游玩分钟数 |
| `sm_anne_mode_guide_server_stop_minutes` | `1800` | 自动停止向老玩家弹出进服引导的本服游玩分钟数 |
