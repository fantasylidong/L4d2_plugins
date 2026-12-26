# [SRV-03] 车队持久化配置预设管理 (`anne_team_preset`)

> **定位**：生还者人数、特感数量与刷特间隔的一键原子化预设切换命令（如 4v4 / 4特15秒 / 6特12秒），适合绑定投票菜单与模式配置。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `SRV-03` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_team_preset`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | morzlee · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `confoglcompmod`（可选对抗框架）、[`SRV-02` (`anne_cvar_shield`)](../anne_cvar_shield/README.md)、[`ANNE-AI-17` (`spawn_vote_menu`)](../../../anne-ai/plugins/spawn_vote_menu/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`SRV-03-anne_team_preset.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/SRV-03-anne_team_preset.zip) |
| **预编译二进制 (`anne_team_preset.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_team_preset.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_team_preset/anne_team_preset.smx) |
| **插件源码 (`anne_team_preset.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_team_preset.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_team_preset/anne_team_preset.sp) |

## 核心功能与解耦设计说明

- **多参数原子联动**：通过单一服务端指令即可同步设置生还者槽位、AI 特感上限、特感刷新间隔及关联护盾状态，避免多条 `sm_cvar` 顺序竞争。
- **与投票系统天然契合**：可直接写入 `configs/cfgs.txt` 供 `SRV-18 (vote_custom_cfg)` 或 `ANNE-AI-17 (spawn_vote_menu)` 调用。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`SRV-03-anne_team_preset.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/SRV-03-anne_team_preset.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_team_preset.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_team_preset`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sm_team_preset` | 控制台/聊天指令 | sm_team_preset <mode_key> <si_count 0..24> <ai_diff 0..6> [map] - Apply or persist Anne team preset across ForceChangeLevel （聊天框 `!team_preset`） |
