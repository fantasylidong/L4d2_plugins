# [ANNE-SRV-24] 原生投票与引擎 KeyValues 底层库 (`nativevote_lib`)

> **定位**：fdxx 编写的 L4D2 引擎原生投票控制器（l4d2_nativevote）与底层内存 KeyValues 读写器（l4d2_source_keyvalues）双插件基础库。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-24` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/nativevote_lib`） |
| **当前版本** | `0.3.0` |
| **作者 / 来源** | fdxx · 社区经典精选 (Community Verbatim) |
| **编译平台** | 跨平台 + GameData（`Linux / Windows` SMX 字节码与双端签名配置 \| `spcomp64 1.12.0.7263`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | 无（独立单功能运行） |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-24-nativevote_lib.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-24-nativevote_lib.zip) |
| **预编译二进制 (`l4d2_nativevote.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_nativevote.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/nativevote_lib/l4d2_nativevote.smx) |
| **插件源码 (`l4d2_nativevote.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`l4d2_nativevote.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/nativevote_lib/l4d2_nativevote.sp) |
| **预编译二进制 (`l4d2_source_keyvalues.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_source_keyvalues.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/nativevote_lib/l4d2_source_keyvalues.smx) |
| **插件源码 (`l4d2_source_keyvalues.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`l4d2_source_keyvalues.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/nativevote_lib/l4d2_source_keyvalues.sp) |
| **公共头文件 (`l4d2_nativevote.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`l4d2_nativevote.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_nativevote.inc) |
| **公共头文件 (`l4d2_source_keyvalues.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`l4d2_source_keyvalues.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d2_source_keyvalues.inc) |
| **签名数据 (`l4d2_source_keyvalues.txt`)** | 放入 `addons/sourcemod/gamedata/` | [`l4d2_source_keyvalues.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_source_keyvalues.txt) |

## 核心功能与解耦设计说明

- **选图与大厅插件的共同基石**：无需第三方 C++ 扩展即可直接驱动 L4D2 原生 F1/F2 投票面板并直接解析引擎内存中的 `missions/*.txt` VPK 战役结构，是 `ANNE-SRV-25 (map_vote)`、`ANNE-SRV-26 (map_changer)`、`ANNE-SRV-28 (adminmenu_mission_list)` 与 `ANNE-SRV-29 (lobby_match_manager)` 的前置依赖包（内含 2 个 `.smx` 二进制）。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-24-nativevote_lib.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-24-nativevote_lib.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `l4d2_nativevote.smx`、`l4d2_source_keyvalues.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load l4d2_nativevote && sm plugins load l4d2_source_keyvalues`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `l4d2_nativevote_version` | ConVar（默认 `"0.2"`） | version |
| `l4d2_nativevote_initiator_auto_voteyes` | ConVar（默认 `"1"`） | If 1, initiator will auto vote yes |
| `l4d2_source_keyvalues_version` | ConVar（默认 `"0.2"`） | version |
| `L4D2NativeVote.DisplayVote` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.GetDisplayText` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.GetInfo` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.GetInfoString` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.GetTitle` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.Initiator.get` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.Initiator.set` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.L4D2NativeVote` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.NoCount.get` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.NoCount.set` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.PlayerCount.get` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.SetDisplayText` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.SetFail` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.SetInfo` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.SetInfoString` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.SetPass` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.SetTitle` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.Value.get` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.Value.set` | Native 接口 | 供外部插件调用的公共 Native API |
| `L4D2NativeVote.YesCount.get` | Native 接口 | 供外部插件调用的公共 Native API |
| `... 等共 43 个 Native` | Native 接口集 | 完整函数签名见上方公共 `.inc` 头文件 |
