# [ANNE-STA-17] Anne 动态 EMS 脚本路程与击杀信息流 HUD (`scripted_hud`)

> 一句话定位：深度定制版 L4D2 屏幕顶部路程/Tank-Witch 百分比、服务器模式参数条与右上角 CS 风格实时击杀播报流（Kill Feed）一体化 HUD 系统。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-17` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/scripted_hud`） |
| **当前版本** | `1.7.1` |
| **作者 / 来源** | `Mart`（原作者）, 东 / `morzlee`（深度重构个人 HUD 定制、多语言切换与 CS 击杀流） |
| **编译平台** | 跨平台含双端签名（`Linux / Windows` SMX 字节码 + 双端 `l4d2_ems_hud_sig.txt` \| `spcomp64 1.12.0.7263`） |
| **必需依赖** | `left4dhooks`（含 `dhooks`）、`sourcescramble`（配 `gamedata/l4d2_ems_hud_sig.txt`）、`clientprefs` |
| **可选增强依赖** | `sendproxy`（安装后每位玩家可通过 `!hud` 独立开关自己的各个 HUD 模块与个人语言，互不干扰） · [`ANNE-SRV-01` (`anne_db`)](../../server/anne_db/README.md) · [`ANNE-AI-01` (`infected_control`)](../../ai-spawn/infected_control/README.md) · `witch_and_tankifier` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、必装 `l4d2_ems_hud_sig.txt`、6 语种翻译与 `.inc`） | [`ANNE-STA-17-scripted_hud.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-17-scripted_hud.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`l4d2_scripted_hud.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/scripted_hud/l4d2_scripted_hud.smx) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`l4d2_ems_hud_sig.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_ems_hud_sig.txt) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发（内部子头文件位于 `include/`） | [`l4d2_scripted_hud.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/scripted_hud/l4d2_scripted_hud.sp) |

## 核心功能说明

- **突破非脚本模式 EMS HUD 限制**：通过 `sourcescramble` + 双端 `l4d2_ems_hud_sig.txt` 内存补丁解锁非突变模式下的 15 个原生 VScript EMS HUD 绘制槽位。
- **Anne 多特与竞技信息实时展示**：动态聚合生还者当前推进路程百分比、Tank / Witch 刷新点位（自动对接 `witch_and_tankifier`）、当前刷特数量与刷新间隔（对接 `infected_control`）、团灭重试次数以及服名标题。
- **右上角 CS 风格击杀流 (`kill_feed`)**：支持最多 7 行滚动击杀图标/文字流，且支持按玩家个人偏好单独隐藏原版聊天死亡提示。
- **千人千面个性化与多语言**：当服务器安装了 `sendproxy` 扩展时，通过 `SendProxy_HookGameRules` 为不同客户端下发各自勾选的 HUD 槽位与显示语言（中/繁/英/日/韩/越），偏好自动跨服持久化至 MySQL 或本地 Cookie；未装 `sendproxy`（如 Windows 服）时亦正常跨平台运行全局 HUD！

## 安装方法

1. 确保服务器已安装 `left4dhooks` 与 `sourcescramble` 扩展（Linux 服强烈推荐同时安装 `sendproxy` 扩展）。
2. 下载 [`ANNE-STA-17-scripted_hud.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-17-scripted_hud.zip) 解压覆盖至 `left4dead2/` 目录（切勿遗漏 `addons/sourcemod/gamedata/l4d2_ems_hud_sig.txt`）。
3. 执行 `sm plugins load l4d2_scripted_hud`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_scripted_hud_enable` | `1` | 插件总开关（`1`=开启，`0`=关闭） |
| `l4d2_scripted_hud_update_interval` | `0.1` | HUD 刷新间隔（秒） |
| `l4d2_scripted_hud_kill_feed_lines` | `7` | 右上角击杀信息流最大显示行数（`1~7`） |
| `!hud` / `!hudmenu` | *(玩家指令)* | 打开个人 HUD 模块开关与信息项定制菜单 |
| `!lang` / `!hudlang` | *(玩家指令)* | 切换个人 HUD 显示语言（简中/繁中/英/日/韩/越） |
| `!spechudon` / `!spechudoff` | *(玩家指令)* | 快捷开启或关闭旁观扩展 HUD 视图 |
| `sm_l4d2_scripted_hud_reload_data` | *(Root 管理员)* | 热重载 `data/l4d2_scripted_hud.cfg` 静态文本配置 |
