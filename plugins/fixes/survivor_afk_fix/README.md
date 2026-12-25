# [ANNE-FIX-19] 多人生还者闲置（GoAwayFromKeyboard）错绑修复 (`survivor_afk_fix`)

> 一句话定位：修复 5+ 多人同角色生还者服务器中，玩家触发系统闲置（`CTerrorPlayer::GoAwayFromKeyboard`）时引擎把闲置旁观关系错误绑定到另一名同角色 Bot、或丢失底部“按左键接管角色”UI 面板的原版缺陷。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-19` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/survivor_afk_fix`） |
| **插件文件名** | `survivor_afk_fix.sp` → `survivor_afk_fix.smx` |
| **当前版本** | `1.0.4` |
| **作者 / 来源** | Lux · Anne 多人套件收录与 `A2S_RULES` 变量精简适配 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks` |
| **配套 GameData** | [`gamedata/survivor_afk_fix.txt`](../../../gamedata/survivor_afk_fix.txt)（含 Linux & Windows 双端签名与虚表偏移） |
| **多人服配套推荐** | [`ANNE-FIX-14` 多人 Charger 冲锋碰撞修复](../charger_collision_patch/README.md) · [`ANNE-FIX-15` 多人电击器修复](../defib_fix/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata/survivor_afk_fix.txt`，解压至 `left4dead2/`） | [`ANNE-FIX-19-survivor_afk_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-19-survivor_afk_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`survivor_afk_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/survivor_afk_fix/survivor_afk_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`survivor_afk_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/survivor_afk_fix/survivor_afk_fix.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名文件（放入 `addons/sourcemod/gamedata/`） | [`survivor_afk_fix.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/survivor_afk_fix.txt) |

## 核心功能与 Anne 增强说明

1. **精准绑定刚生成的替身 `survivor_bot`**：
   - 在 5+ 多人房间里，当存在两名同角色玩家（例如两个 Rochelle）时，原版 `CTerrorPlayer::GoAwayFromKeyboard` 在创建替身 Bot 后按角色类型查找绑定对象，极易把闲置玩家绑定到别人原有的同名 Bot 上，导致抢夺他人角色或自身原装备丢失。
   - 本插件在 `GoAwayFromKeyboard` 的 `Pre → Post` 单线程执行栈内捕获 `OnEntityCreated` 刚刚新建的真实 `survivor_bot` 实体，拦截原版错误的 `SurvivorBot::SetHumanSpectator` 调用，改为在 `Post` 阶段显式将该新 Bot 与闲置玩家执行 `SetHumanSpectator` + `CTerrorPlayer::SetObserverTarget` 精确配对。
2. **强制补发接管 UI 面板（`takeover_survivor_bar`）**：
   - 主动向闲置客户端下发 `VGUIMenu` `takeover_survivor_bar` 消息，修复多人服切闲置后偶发无左键接管提示条的 UI Bug。

## 安装方法

1. 确保服务器已安装 `DHooks` 扩展。
2. 下载 [`ANNE-FIX-19-survivor_afk_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-19-survivor_afk_fix.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load survivor_afk_fix`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `survivor_afk_fix_ver` | `1.0.4` | 只读版本号标识（默认生产构建 `DEBUG 0`，加载即自动生效） |
