# [SRV-04] 动态模式插件加载与锁定管理器 (`plugin_manager`)

> **定位**：运行时插件按需动态加载、卸载与状态查询管理器，搭配 untracked_cvars 干净清理卸载残留参数。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `SRV-04` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/plugin_manager`） |
| **当前版本** | `1.2.6` |
| **作者 / 来源** | Confogl Team, 东 (fantasylidong) · 定制改版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `confoglcompmod`（可选对抗框架）、[`SRV-02` (`anne_cvar_shield`)](../anne_cvar_shield/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`SRV-04-plugin_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/SRV-04-plugin_manager.zip) |
| **预编译二进制 (`plugin_manager.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`plugin_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/plugin_manager/plugin_manager.smx) |
| **插件源码 (`plugin_manager.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`plugin_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/plugin_manager/plugin_manager.sp) |

## 核心功能与解耦设计说明

- **动态模式拼装底座**：允许根据比赛配置（如 Confogl 药役、多特合作或单人模式）在运行时批量启用或卸载 `optional/` 目录下的子插件，无需重启 SRCDS。
- **无污染配置回滚**：结合 `untracked_cvars` 记录动态插件修改过的引擎 ConVar，在模式卸载时精准还原默认状态。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`SRV-04-plugin_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/SRV-04-plugin_manager.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `plugin_manager.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load plugin_manager`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `pm_cvar_restore_enable` | ConVar（默认 `"1"`） | Restore listed ConVar values and bounds after match unload, before refreshing plugins. |
| `pm_cvar_restore_debug` | ConVar（默认 `"0"`） | Log pre-match ConVar capture and restore details. |
| `pm_baseline_sv_pure` | ConVar（默认 `"-2"`） | sv_pure on match unload (-2 uses the last observed pre-match level, -1 skips, 0-2 override). |
| `pm_refresh_execcfg` | ConVar（默认 `"anne_p.cfg;sourcemod/player_weapon_attrs_autoload.cfg"`） | Optional semicolon-separated cfg files under cfg/ executed after sm plugins refresh when not switching match modes. |
| `pm_match_post_execcfg` | ConVar（默认 `"sourcemod/player_weapon_attrs_autoload.cfg"`） | Optional semicolon-separated cfg files under cfg/ inserted into staged match plugin loads before weapon-preset / stats dependent commands when present. |
| `pm_unload_plugins` | 服务端指令 | pm_unload_plugins [match\|refresh] - Unloads every unprotected plugin from last to first loaded, restores ConVar baseline, then reloads auto-load plugins if \"refresh\" is given. |
| `pm_protect` | 服务端指令 | pm_protect <plugin> - Keeps a plugin loaded through pm_unload_plugins. |
| `pm_protect_list` | 服务端指令 | Lists the protected plugins. |
| `pm_cvar_baseline_capture` | 服务端指令 | pm_cvar_baseline_capture [force] - Captures the listed ConVars outside a match. |
| `pm_cvar_baseline_restore` | 服务端指令 | pm_cvar_baseline_restore - Restores the listed ConVars outside a match. |
| `pm_cvar_baseline_diff` | 服务端指令 | pm_cvar_baseline_diff [limit] - Lists differences from the pre-match snapshot. |
| `PM_ClearStagedCfgs` | Native 接口 | 供外部插件调用的公共 Native API |
| `PM_GetMatchBaseline` | Native 接口 | 供外部插件调用的公共 Native API |
| `PM_IsStagedExecPending` | Native 接口 | 供外部插件调用的公共 Native API |
| `PM_PrepareMatchRestore` | Native 接口 | 供外部插件调用的公共 Native API |
| `PM_QueueStagedCfg` | Native 接口 | 供外部插件调用的公共 Native API |
