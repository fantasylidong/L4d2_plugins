# [ANNE-SRV-20] 刷特参数与预设投票菜单 (`spawn_vote_menu`)

> **定位**：专为多特战役设计的 BuiltinVotes 可视化刷特数量与刷新秒数分级投票菜单（!spawnvote / !sivote），原生联动护盾与预设持久化。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-20` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/spawn_vote_menu`） |
| **当前版本** | `1.0.8` |
| **作者 / 来源** | Anne Team, 东 · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `builtinvotes` |
| **可选协同模块** | `ANNE-SRV-01`、`ANNE-SRV-02`、`ANNE-AI-01` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-20-spawn_vote_menu.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-20-spawn_vote_menu.zip) |
| **预编译二进制 (`spawn_vote_menu.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`spawn_vote_menu.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/spawn_vote_menu/spawn_vote_menu.smx) |
| **插件源码 (`spawn_vote_menu.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`spawn_vote_menu.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/spawn_vote_menu/spawn_vote_menu.sp) |
| **多语言翻译 (`spawn_vote_menu.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`spawn_vote_menu.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/spawn_vote_menu.phrases.txt) |
| **多语言翻译 (`vote.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`vote.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/vote.phrases.txt) |
| **配置 / SQL 模板 (`databases.cfg.example`)** | 参考模板配置服务端或初始化表结构 | [`databases.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/databases.cfg.example) |

## 核心功能与解耦设计说明

- **友好的二级可视化刷特投票**：让非管理员玩家无需记忆复杂的 `sm_cvar` 命令即可发起如“6特 12秒”、“8特 10秒”等组合难度投票，并与 `ANNE-SRV-02 (anne_cvar_shield)` 协同锁定投票结果防止过关被重置。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-20-spawn_vote_menu.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-20-spawn_vote_menu.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `spawn_vote_menu.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load spawn_vote_menu`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sm_spawnvote_preset_db` | ConVar（默认 `"storage-local"`） | 刷特预设数据库配置名，支持 MySQL 或 SQLite |
| `sm_spawnvote_preset_table` | ConVar（默认 `"spawn_vote_presets"`） | 刷特预设数据库表名 |
| `sm_spawnvote` | 控制台/聊天指令 | 打开刷特投票菜单 （聊天框 `!spawnvote`） |
| `sm_sivote` | 控制台/聊天指令 | 打开刷特投票菜单 （聊天框 `!sivote`） |
| `sm刷特` | 控制台/聊天指令 | 打开刷特投票菜单 |
| `sm_spawnpreset_save` | 管理员指令 | 保存当前刷特设置为预设: sm_spawnpreset_save <名字> （聊天框 `!spawnpreset_save`） |
| `sm_spawnpreset_delete` | 管理员指令 | 删除刷特预设: sm_spawnpreset_delete <名字> （聊天框 `!spawnpreset_delete`） |
| `sm_spawnpreset_list` | 控制台/聊天指令 | 列出当前模式刷特预设 （聊天框 `!spawnpreset_list`） |
