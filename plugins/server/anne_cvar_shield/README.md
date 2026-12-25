# [ANNE-SRV-02] Anne CVar 参数保护与持久化盾 (`anne_cvar_shield`)

> **定位**：特感上限与复活间隔等关键参数防覆盖护盾，防止配置加载或第三方插件意外篡改玩家投票锁定的难度参数。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-02` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_cvar_shield`） |
| **当前版本** | `2.3.0` |
| **作者 / 来源** | morzlee / AnneHappy · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `ANNE-SRV-03`、`ANNE-SRV-20`、`ANNE-SRV-21` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-02-anne_cvar_shield.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-02-anne_cvar_shield.zip) |
| **预编译二进制 (`anne_cvar_shield.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_cvar_shield.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_cvar_shield/anne_cvar_shield.smx) |
| **插件源码 (`anne_cvar_shield.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_cvar_shield.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_cvar_shield/anne_cvar_shield.sp) |
| **公共头文件 (`anne_cvar_shield.inc`)** | 供其他插件编译引用（放入 `addons/sourcemod/scripting/include/`） | [`anne_cvar_shield.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/anne_cvar_shield.inc) |

## 核心功能与解耦设计说明

- **投票锁值防回滚**：当玩家通过刷特投票菜单（如 `ANNE-SRV-20`）设定特感数量与刷特时间后，护盾接管目标 ConVar 的变更钩子，拦截非授权的地图配置重置。
- **显式白名单放行**：提供 `AnneCvarShield_*` Native 接口与管理员旁路指令，允许合法的模式切换器或投票模块安全更新受保护的 ConVar。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-02-anne_cvar_shield.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-02-anne_cvar_shield.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_cvar_shield.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_cvar_shield`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `anne_cvar_shield_enable` | ConVar（默认 `"1"`） | Enable Anne SI limit cvar shield. |
| `anne_cvar_shield_debug` | ConVar（默认 `"0"`） | Log Anne CVar Shield actions. |
| `anne_cvar_shield_sync_versus_limits` | ConVar（默认 `"1"`） | Mirror z_*_limit, z_versus_*_limit, and infected_control inf_*_limit targets for each SI class. |
| `anne_cvar_shield_capture` | 服务端指令 | Capture current Anne SI limit cvars as shield targets. |
| `AnneCvarShield_AuthorizeTarget` | Native 接口 | 供外部插件调用的公共 Native API |
