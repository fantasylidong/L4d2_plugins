# [ANNE-GP-22] 玩家个人射击后坐力与受击视角去抖开关 (`punch_angle`)

> 一句话定位：允许每位玩家通过 !recoil / !punch 独立开关开火垂直上跳与受击屏幕视角抖动，自动软适配 RPG 数据库或本地 Cookie 持久化。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-22` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/punch_angle`） |
| **当前版本** | `1.4.1` |
| **作者 / 来源** | sorallll, blueblur, morzlee · Anne 双模持久化定制版（`#undef REQUIRE_PLUGIN` 可选联动 `rpg`，无库自动降级 Cookie） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData 签名 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dhooks`、`clientprefs` |
| **可选联动 / 配套模块** | [`ANNE-STA-03` RPG 商店核心](../../stats-rpg/anne_rpg/README.md)（可选软联动，未装时自动使用 SourceMod `clientprefs` 本地存储） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-22-punch_angle.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-22-punch_angle.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`punch_angle.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/punch_angle/punch_angle.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`punch_angle.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/punch_angle/punch_angle.sp) |
| **配套签名文件 (`gamedata` Raw)** | 必装，放入 `addons/sourcemod/gamedata/` | [`punch_angle.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/punch_angle.txt) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`punch_angle.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/punch_angle.phrases.txt) |

## 核心功能与解耦设计说明

- **按玩家个体生效的去抖体验**：借助 `DHooks` 拦截视角上跳函数并按客户端动态同步 `z_gun_vertical_punch` 副本，想体验无抖动爽快拉枪的玩家与偏好原版手感的玩家可在同一服务器互不干扰。
- **RPG 与本地 Cookie 无缝双模切换**：通过 `#undef REQUIRE_PLUGIN` 软接入 `rpg`；若服务器装有 Anne RPG 数据库则读写玩家云端 `RECOIL` 偏好，未装 RPG 的任意第三方服务器则自动读写 `punch_angle_cookie`（同样支持 `!settings` 菜单）。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-22-punch_angle.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-22-punch_angle.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`punch_angle.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/punch_angle/punch_angle.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load punch_angle` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `punch_angle_toggle` | `1` | 服务器全局总开关（`1`=允许玩家使用视角去抖功能，`0`=全服强制恢复原版后坐力抖动） |
| `sm_recoil` | `(客户端指令)` | 玩家切换个人开火后坐力与受击屏幕去抖开关（聊天框输入 `!recoil`） |
| `sm_punch` | `(客户端指令)` | `sm_recoil` 的同义快捷指令（聊天框输入 `!punch`） |
