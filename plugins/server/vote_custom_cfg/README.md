# [ANNE-SRV-21] 自定义配置与命令投票菜单 (`vote_custom_cfg`)

> **定位**：从 extend/vote.sp 解耦出的纯净自定义菜单配置投票插件（!vote / !cancelvote），零 SourceBans++ 强依赖，驱动 configs/cfgs.txt 树状投票项。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-21` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/vote_custom_cfg`） |
| **当前版本** | `1.6.0` |
| **作者 / 来源** | 东 · 原创自研 (Anne / 东) |
| **拆解来源** | 自 `extend/vote.sp` 独立解耦拆分 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `builtinvotes`、`left4dhooks` |
| **可选协同模块** | `ANNE-SRV-20`、`ANNE-SRV-22`、`ANNE-SRV-29`、`ANNE-SRV-43` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-21-vote_custom_cfg.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-21-vote_custom_cfg.zip) |
| **预编译二进制 (`vote_custom_cfg.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`vote_custom_cfg.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/vote_custom_cfg/vote_custom_cfg.smx) |
| **插件源码 (`vote_custom_cfg.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`vote_custom_cfg.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/vote_custom_cfg/vote_custom_cfg.sp) |
| **多语言翻译 (`vote.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/vote.phrases.txt) |
| **配置 / SQL 模板 (`cfgs.txt`)** | 参考模板配置服务端或初始化表结构 | [`cfgs.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/cfgs.txt) |

## 核心功能与解耦设计说明

- **与封禁惩罚逻辑彻底解耦**：原版 `extend/vote.sp` 将配置投票与 `sourcebanspp` / `l4dstats` 强行绑死在一个文件里；拆分后本插件专注于读取 `configs/cfgs.txt` 发起配置与命令投票，任何未安装 SourceBans++ 的轻量服务器均可直接运行。
- **完善的安全护栏**：内置离开安全屋后禁止投票重开当前地图（`sm_restartmap`）、归档版本 AI 参数保护、与 `ANNE-SRV-29` 大厅解绑项自动联动、以及 Confogl 比赛模式卸载后自动恢复默认投票菜单文件。若 `cfgs.txt` 中配置了 `sm_spawnvote` / `sm_votekick` / `sm_voteban`，会自动无缝转发给对应独立模块。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-21-vote_custom_cfg.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-21-vote_custom_cfg.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `vote_custom_cfg.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load vote_custom_cfg`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `votecfgfile` | ConVar（默认 `"configs/cfgs.txt"`） | 投票配置文件路径（相对于 addons/sourcemod/ 目录） |
| `sm_vote` | 控制台/聊天指令 | 打开自定义配置与指令投票菜单 （聊天框 `!vote`） |
| `sm_cancelvote` | 管理员指令 | 管理员终止当前进行中的 BuiltinVotes 投票 （聊天框 `!cancelvote`） |
