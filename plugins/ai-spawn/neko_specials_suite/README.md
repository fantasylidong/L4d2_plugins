# [ANNE-AI-36] Neko 多特刷特与玩家投票套件（冷启动 !ntg 修复版） (`neko_specials_suite`)

> **定位**：基于 BinHooks 的 Neko 多特战役五件套（刷特核心 NekoSpecials + 击杀统计 NekoKillHud + 玩家投票 NekoVote + 动态服名 NekoServerName + 管理菜单 NekoAdminMenu），已修复刚开服非管理员无法用 !ntg 投票修改特感配置的问题。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-36` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/neko_specials_suite`） |
| **当前版本** | `1.0-fix` |
| **作者 / 来源** | Neko Channel, Mr Cheng (东 修复开服首次 !ntg 失效) · 社区二改 / Anne 深度适配 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)`、`binhooks (Neko 体系外部前置扩展，需服主另行安装 binhooks 扩展与对应 gamedata)`、`nativevotes (仅 NekoVote.smx 需要)` |
| **可选加速 / 协同** | `topmenus / adminmenu (仅 NekoAdminMenu.smx 需要)` |
| **关联模块** | `ANNE-AI-01` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-36-neko_specials_suite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-36-neko_specials_suite.zip) |
| **预编译二进制 (`NekoSpecials.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`NekoSpecials.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoSpecials.smx) |
| **插件源码 (`NekoSpecials.sp`)** | 代码审阅或二次开发 | [`NekoSpecials.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoSpecials.sp) |
| **预编译二进制 (`NekoKillHud.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`NekoKillHud.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoKillHud.smx) |
| **插件源码 (`NekoKillHud.sp`)** | 代码审阅或二次开发 | [`NekoKillHud.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoKillHud.sp) |
| **预编译二进制 (`NekoVote.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`NekoVote.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoVote.smx) |
| **插件源码 (`NekoVote.sp`)** | 代码审阅或二次开发 | [`NekoVote.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoVote.sp) |
| **预编译二进制 (`NekoServerName.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`NekoServerName.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoServerName.smx) |
| **插件源码 (`NekoServerName.sp`)** | 代码审阅或二次开发 | [`NekoServerName.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoServerName.sp) |
| **预编译二进制 (`NekoAdminMenu.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`NekoAdminMenu.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoAdminMenu.smx) |
| **插件源码 (`NekoAdminMenu.sp`)** | 代码审阅或二次开发 | [`NekoAdminMenu.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/neko_specials_suite/NekoAdminMenu.sp) |
| **公共头文件 (`binhooks.inc`)** | 供其他插件编译期调用 Native / Forward | [`binhooks.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/binhooks.inc) |
| **公共头文件 (`nekotools.inc`)** | 供其他插件编译期调用 Native / Forward | [`nekotools.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/neko/nekotools.inc) |
| **公共头文件 (`nekonative.inc`)** | 供其他插件编译期调用 Native / Forward | [`nekonative.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/neko/nekonative.inc) |
| **公共头文件 (`nativevotes.inc`)** | 供其他插件编译期调用 Native / Forward | [`nativevotes.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/nativevotes.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **Neko 多特战役独立生态套件**：基于外部 `binhooks` 扩展运行，与 Anne `infected_control` 刷特体系二选一使用。

- **修复刚开服 `!ntg` 投票失效 Bug**：针对 Neko 多特体系刚启动时普通玩家无法呼出 `!ntg` 调整特感数量/刷特时间的问题做了专门修正。
- **5 插件模块化按需选装**：压缩包内同时提供 `NekoSpecials.smx`（核心刷特，必装）、`NekoVote.smx`（`!ntg` 玩家投票，可选）、`NekoKillHud.smx`（击杀/友伤/Tank 伤害 HUD，可选）、`NekoServerName.smx`（动态服名，可选）、`NekoAdminMenu.smx`（`!admin` 菜单集成，可选），服主可只取所需模块放入 `plugins/`。注意：**切勿与 Anne 体系 `ANNE-AI-01 (infected_control)` 同时加载**，且运行前须先安装 Neko 社区 `binhooks` 扩展。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-36-neko_specials_suite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-36-neko_specials_suite.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `NekoSpecials.smx`, `NekoKillHud.smx`, `NekoVote.smx`, `NekoServerName.smx`, `NekoAdminMenu.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load NekoSpecials`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_nhud` | *(管理员命令)* | hud菜单 |
| `sm_reloadhudconfig` | *(管理员命令)* | 重载HUD配置文件 |
| `sm_updatehudconfig` | *(管理员命令)* | 写入HUD配置文件 |
| `sm_resethudconfig` | *(管理员命令)* | 重置HUD配置文件 |
| `sm_updateservername` | *(管理员命令)* | 执行服务器名字更新 |
| `sm_ntg` | *(管理员命令)* | 打开管理员特感菜单 |
| `sm_ntgversion` | *(管理员命令)* | Neko多特版本&状态查询 |
| `sm_reloadntgconfig` | *(管理员命令)* | 重载多特配置文件 |
| `sm_updatentgconfig` | *(管理员命令)* | 写入多特配置文件 |
| `sm_resetntgconfig` | *(管理员命令)* | 重置多特配置文件 |
| `sm_tgvote` | *(玩家/控制台命令)* | 打开特感投票菜单 |
| `sm_tgvoteadmin` | *(管理员命令)* | 打开管理员投票控制菜单 |
| `KillHud_FriendlyFire` | `"1"` | [0=关\|1=开]禁用/启用友伤统计显示 |
| `KillHud_KillSpecials` | `"1"` | [0=关\|1=开]禁用/启用击杀特感统计显示 |
| `KillHud_KillTank` | `"1"` | [0=关\|1=开]禁用/启用对坦克统计显示 |
| `KillHud_AllowBot` | `"1"` | [0=关\|1=开]禁用/启用Bot算进排名中 |
| `KillHud_AllKill` | `"1"` | [0=关\|1=开]禁用/启用其他统计显示 |
| `KillHud_Show` | `"1"` | [0=开局\|1=出安全区]后显示HUD |
| `CKillHud_AllKillStyle2` | `"0"` | [0=章节\|1=地图]0为右下角或聊天栏显示每章节总击杀数/1为显示地图总击杀数 |
| `KillHud_HudStyle` | `"2"` | Hud风格[0=关\|1=样式1\|2=样式2\|3=自定义样式\|4=聊天栏输出] |
| `KillHud_CStyleFriendXY` | `"0.2 0.0"` | 自定义Hud位置[友伤][坐标最大值为1.0,对应分别为x轴与y轴] |
| `KillHud_CStyleSpecialsXY` | `"0.0 0.0"` | 自定义Hud位置[击杀][坐标最大值为1.0,对应分别为x轴与y轴] |
| `KillHud_CStyleTankXY` | `"0.0 0.3"` | 自定义Hud位置[坦克][坐标最大值为1.0,对应分别为x轴与y轴] |
| `KillHud_CStyleAllKillXY` | `"0.73 0.9"` | 自定义Hud位置[其他][坐标最大值为1.0,对应分别为x轴与y轴] |
| `KillHud_StyleChatDelay` | `"30"` | 样式4聊天框循环输出延迟 |
| `ServerName_AutoUpdate` | `"1"` | [0=关\|1=开]禁用/启用自动更新服务器名字功能[显示路程需要打开] |
| `ServerName_UpdateTime` | `"15"` | 服务器名字自动更新延迟 |
| `ServerName_ShowTimeSeconds` | `"1"` | [0=关\|1=开]禁用/启用计时显秒 |
| `Special_PluginStatus` | `"1"` | [0=关\|1=开]禁用/启用刷特[禁用后插件将不会刷出特感，若Special_CanCloseDirector为打开状态，将会一只特感都不会刷出] |
| `Special_Fast_Response` | `"1"` | [0=关\|1=开]禁用/启用更快的特殊感染反应[建议开着就好] |
| `Special_CanCloseDirector` | `"0"` | [0=关\|1=开]是否插件控制导演系统开关[若刷不出坦克请关掉此选项，此选项能让单一特感刷新模式时防止其他类型的特感刷出来，如果发现开了单一特感类型刷新时会出现其他特感，请开启，开启后请配合boss_spawn插件食用] |
| `Special_LeftPoint_SpawnTime` | `"16.0"` | 离开安全区域后多久刷特[默认5.0秒] |
| `Special_Spawn_Time` | `"35"` | 全局特感刷新时间间隔[3-180] |
| `Special_Spawn_Time_DifficultyChange` | `"0"` | [0=关\|1=开]禁用/启用根据游戏难度改变刷特时间[启用后-全局特感刷新时间间隔-将不会生效] |
| `Special_Spawn_Time_Easy` | `"25"` | 简单难度特感刷新时间间隔[3-180] |
| `Special_Spawn_Time_Normal` | `"20"` | 普通难度特感刷新时间间隔[3-180] |
| `Special_Spawn_Time_Hard` | `"15"` | 高级难度特感刷新时间间隔[3-180] |
| `Special_Spawn_Time_Impossible` | `"10"` | 专家难度特感刷新时间间隔[3-180] |
| `Special_Num` | `"4"` | 特感初始的刷新数量[1-32] |
| `Special_AddNum` | `"1"` | 特感每次进人增加数量[0-8][前提请设置Special_PlayerAdd] |
| `Special_PlayerNum` | `"4"` | 玩家初始计算人数[1-32][意思为从第几个玩家开始，来增加特感数量，低于或等于这个数值则按Special_Num的数量刷特，如果不会弄就不需要改这个] |
| `Special_PlayerAdd` | `"1"` | 玩家增加数量[1-8][玩家每进几个人，才增加Special_AddNum数量的特感，Special_AddNum不为0才生效] |
| `Special_PlayerCountSpec` | `"0"` | [0=关\|1=开]计算玩家人数时，是否把旁观者也算进去[这个会把旁观者也算进去，非常不建议打开!] |
| `Special_Num_NotCul_Death` | `"0"` | [0=关\|1=开]计算玩家人数时，不把死亡玩家也算进去[这个不会把死亡玩家也算进去，非常不建议打开!] |
| `Special_Random_Mode` | `"0"` | [0=关\|1=开]启用随机特感[开启后会随机Special_Default_Mode中包含的模式，仅供娱乐] |
| `Special_Default_Mode` | `"7"` | 指定刷新模式(当随机特感关闭生效)[1=全猎人\|2=全牛\|3=全猴子\|4=全口水\|5=全胖子\|6=全舌头\|7=默认][默认模式为全部特感类型都会刷新，其他为单一类型刷新] |
| `Special_Spawn_Mode` | `"1"` | [0=引擎\|1=普通\|2=噩梦\|3=地狱]特感生成方式[引擎就是游戏自带的导演系统，普通是插件默认选项比较适合普通玩家，噩梦与地狱适合大佬游玩，地狱是最高难度，噩梦与地狱刷特位置会比较近] |
| `Special_IsModeInNormal` | `"1"` | [1=模式1(默认)\|2=模式2]在Special_Spawn_Mode的普通、噩梦、地狱模式下有效的子模式,只有1和2可选，具体说明请看插件的说明书。 |
| `Special_Spawn_Tank_Alive` | `"1"` | [0=关\|1=开]特感是否在坦克活着时刷新 |
| `Special_Spawn_Tank_Alive_Pro` | `"0"` | [0=关\|1=开]当坦克活着时，特感强制在刷新的时候被踢出[开启后可试图修复CSpecial_Spawn_Tank_Alive关闭后坦克存活依旧刷特问题] |
| `Special_AutoKill_StuckTank` | `"0"` | [0=关\|1=开]自动处死卡住的坦克[有防卡插件可以关闭] |
| `Special_Show_Tips` | `"1"` | [0=关\|1=开]显示特感数量改变提示 |
| *(其余 50 项细分参数)* | - | 详见源码 `CreateConVar` 定义或首次加载后自动生成的配置 |
