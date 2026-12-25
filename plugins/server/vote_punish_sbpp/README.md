# [ANNE-SRV-22] 玩家投票踢人与 SourceBans++ 封禁 (`vote_punish_sbpp`)

> **定位**：从 extend/vote.sp 解耦并加固的独立玩家投票踢人（!votekick）与投票封禁（!voteban）模块，支持 SourceBans++ 与 l4d_stats 积分门槛软联动。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-22` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/vote_punish_sbpp`） |
| **当前版本** | `1.6.0` |
| **作者 / 来源** | 东 · 原创自研 (Anne / 东) |
| **拆解来源** | 自 `extend/vote.sp` 独立解耦拆分 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `builtinvotes` |
| **可选协同模块** | `ANNE-SRV-21`、`ANNE-SRV-45`、`ANNE-STA-01` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-22-vote_punish_sbpp.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-22-vote_punish_sbpp.zip) |
| **预编译二进制 (`vote_punish_sbpp.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`vote_punish_sbpp.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/vote_punish_sbpp/vote_punish_sbpp.smx) |
| **插件源码 (`vote_punish_sbpp.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`vote_punish_sbpp.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/vote_punish_sbpp/vote_punish_sbpp.sp) |
| **多语言翻译 (`vote.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/vote.phrases.txt) |

## 核心功能与解耦设计说明

- **修复原版异步槽位复用与库卸载隐患**：改用 `UserId` 跨 20 秒投票窗口追踪目标玩家（杜绝被投玩家秒退后新进服玩家顶替槽位被误封），并修复了原版 `OnLibraryRemoved` 布尔状态未置 `false` 的缺陷。
- **弹性软依赖降级**：若服务器安装了 `ANNE-SRV-45 (sbpp_anne_suite)` 则调用 `SBPP_BanPlayer` 写入全局封禁库，未安装时自动回退至原版 `BanClient` 本地封禁；若安装了 `ANNE-STA-01 (l4d_stats)` 则自动校验发起者积分门槛（默认 100,000 分才可发起封禁投票），严防萌新或捣乱小号滥用封禁权。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-22-vote_punish_sbpp.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-22-vote_punish_sbpp.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `vote_punish_sbpp.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load vote_punish_sbpp`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sm_votekick_enable` | ConVar（默认 `"1"`） | 是否允许玩家发起 !votekick 投票踢人 (1=开启, 0=关闭) |
| `sm_voteban_enable` | ConVar（默认 `"1"`） | 是否允许玩家发起 !voteban 投票封禁 (1=开启, 0=关闭) |
| `sm_voteban_duration` | ConVar（默认 `"1440"`） | 投票封禁持续时长（分钟，默认 1440 = 1 天） |
| `sm_voteban_min_score` | ConVar（默认 `"100000"`） | 当加载 l4d_stats 时，发起 !voteban 所需的最低玩家积分（0=不限制） |
| `sm_votepunish_pass_ratio` | ConVar（默认 `"0.60"`） | 投票踢出/封禁通过所需的赞成票比例 |
| `sm_votekick` | 控制台/聊天指令 | 打开玩家投票踢出菜单 （聊天框 `!votekick`） |
| `sm_voteban` | 控制台/聊天指令 | 打开玩家投票封禁菜单 （聊天框 `!voteban`） |
