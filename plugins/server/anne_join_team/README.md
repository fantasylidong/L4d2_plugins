# [ANNE-SRV-05] Anne 纯净阵营切换与智能接管 Bot (`anne_join_team`)

> **定位**：从旧版巨石 join.sp 彻底剥离出的纯内存零依赖换队与智能接管 Bot 插件（!join / !jg / !s / !away / !getbot / 聊天框数字 1/2/3）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-05` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_join_team`） |
| **当前版本** | `2.0.0` |
| **作者 / 来源** | 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选协同模块** | `infected_control (ANNE-AI-01)`、`anne_steam_auth_guard (ANNE-SRV-06)`、`ANNE-SRV-06`、`ANNE-SRV-07`、`ANNE-SRV-08`、`ANNE-SRV-09`、`ANNE-SRV-10` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-05-anne_join_team.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-05-anne_join_team.zip) |
| **预编译二进制 (`anne_join_team.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_join_team.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_join_team/anne_join_team.smx) |
| **插件源码 (`anne_join_team.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_join_team.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_join_team/anne_join_team.sp) |
| **多语言翻译 (`join.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`join.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/join.phrases.txt) |

## 核心功能与解耦设计说明

- **彻底解耦零外部强依赖**：旧版 `join.sp` 硬塞了数据库查询、网页 MOTD、SteamWorks 家庭共享鉴权、Updater 自动更新与角色菜单；本模块将其剥离为**纯内存零数据库、零 SteamWorks、零网页弹窗**的纯粹换队核心。
- **智能第一视角 Bot 接管**：旁观者使用 `!join` / `!jg` 或输入 `2` 时，优先接管自己正在第一视角观察的空闲生还者 Bot；若无目标则弹出 `!getbot` 选人菜单或自动分配存活 Bot。
- **可选软联动安全守卫**：自动通过可选 Native 探测 `ANNE-SRV-06 (anne_steam_auth_guard)`（未完成 Steam 验票者禁止进队）与 `ANNE-AI-01 (infected_control)`（非内鬼模式禁止人类加入特感队），未安装对应插件时自动放行。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-05-anne_join_team.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-05-anne_join_team.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_join_team.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_join_team`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `join_enable_inf` | ConVar（默认 `"1"`） | 是否允许玩家手动加入特感阵营 (0=禁止, 1=允许) |
| `join_away_delay` | ConVar（默认 `"3.0"`） | 生还者执行 !away/!s 进入旁观前的延迟秒数 (0=立即切换) |
| `sm_away` | 控制台/聊天指令 | Switch to spectator after safe delay （聊天框 `!away`） |
| `sm_afk` | 控制台/聊天指令 | Switch to spectator after safe delay （聊天框 `!afk`） |
| `sm_spec` | 控制台/聊天指令 | Switch to spectator after safe delay （聊天框 `!spec`） |
| `sm_s` | 控制台/聊天指令 | Switch to spectator after safe delay （聊天框 `!s`） |
| `sm_joininfected` | 控制台/聊天指令 | Join infected team （聊天框 `!joininfected`） |
| `sm_team3` | 控制台/聊天指令 | Join infected team （聊天框 `!team3`） |
| `sm_inf` | 控制台/聊天指令 | Join infected team （聊天框 `!inf`） |
| `sm_infected` | 控制台/聊天指令 | Join infected team （聊天框 `!infected`） |
| `sm_zombie` | 控制台/聊天指令 | Join infected team （聊天框 `!zombie`） |
| `sm_join` | 控制台/聊天指令 | Join survivor team or take over watched bot （聊天框 `!join`） |
| `sm_jg` | 控制台/聊天指令 | Join survivor team or take over watched bot （聊天框 `!jg`） |
| `sm_team2` | 控制台/聊天指令 | Join survivor team or take over watched bot （聊天框 `!team2`） |
| `sm_joingame` | 控制台/聊天指令 | Join survivor team or take over watched bot （聊天框 `!joingame`） |
| `sm_survivor` | 控制台/聊天指令 | Join survivor team or take over watched bot （聊天框 `!survivor`） |
| `sm_getbot` | 控制台/聊天指令 | Choose a free survivor bot to take over （聊天框 `!getbot`） |
