# [ANNE-GP-21] 管理员自身对队友友伤开关（`!noff` 独立解耦版） (`admin_noff`)

> 一句话定位：从 rygive 解耦独立的零依赖管理员会话级自身友伤免疫开关（!noff），支持枪械与投掷物归属溯源、按需动态挂卸伤害钩子与 PVP 模式安全锁。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-21` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/admin_noff`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | morzlee · 从 `rygive.sp` 彻底解耦独立的原创微插件（零 RPG / 零数据库 / 零 GameData / 零 `left4dhooks` 依赖） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外第三方扩展依赖（仅需 SourceMod 内置基础库） |
| **可选联动 / 配套模块** | [`ANNE-GP-20` 管理员物资菜单 (`rygive`)](../rygive_menu/README.md)（可选联动，对外暴露 `AdminNoFF_IsEnabled` 供菜单同步状态） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-21-admin_noff.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-21-admin_noff.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`admin_noff.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/admin_noff/admin_noff.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`admin_noff.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/admin_noff/admin_noff.sp) |

## 核心功能与解耦设计说明

- **彻底告别 3,185 行刷物菜单捆绑**：很多纯净战役/药役服主只需要 `!noff`（管理员带萌新或测试时防止自己黑枪打倒队友），不想在正式服安装整套 `rygive` 刷枪刷怪菜单与 `rygive.txt` 签名文件；现拆分为单文件 `.smx` 零外部依赖直接加载。
- **精准投掷物归属溯源与自伤保留**：同时拦截 `SDKHook_TraceAttack`（消除被黑枪屏幕抖动与飙血）与 `SDKHook_OnTakeDamage`，支持通过 `m_hOwnerEntity` / `m_hThrower` 追溯燃烧瓶、土制炸弹与榴弹发射器归属，且严格保留管理员对自己的自伤（防无成本踩火/炸跳作弊）。
- **零空转热路径与 PVP 防滥用门禁**：仅当场上有管理员开启 `!noff`（`g_iSelfNoFFCount > 0`）时才动态挂载 `SDKHook`，无人开启时 0 CPU 开销；默认自动识别并禁止在真人对抗/清道夫 PVP 模式开启（且排除仅持 `c` 权限位的普通嘉宾）。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-21-admin_noff.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-21-admin_noff.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`admin_noff.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/admin_noff/admin_noff.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load admin_noff` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `sm_noff` | `(管理员指令)` | 切换或显式设置自身对队友友伤免疫：`!noff` / `!noff on` / `!noff off`（要求具备除 `c` 以外的正式管理员权限） |
| `sm_noff_enable` | `1` | 是否启用管理员自身友伤开关功能（`1`=开启，`0`=关闭并立即清空在场状态） |
| `sm_noff_allow_pvp` | `0` | 是否允许在真人对抗/清道夫等 PVP 模式中使用 `!noff`（默认 `0` 仅限合作/写实/Anne PVE 模式） |
