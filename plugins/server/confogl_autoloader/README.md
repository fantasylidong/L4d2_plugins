# [ANNE-SRV-42] 服务器冷启动默认模式配置自动加载器 (`confogl_autoloader`)

> **定位**：解决 L4D2 服务器进程冷启动（或经 `linux_auto_restart` 空服重启）后停留在原版无插件/无配置裸服状态的问题：在 `server.cfg` 末尾或控制台调用 `sm_startmode` 时自动检查 `sv_tags`，仅当尚未载入任何业务模式时自动执行 `sm_forcematch` 加载指定默认配置。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-42` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/confogl_autoloader`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创自研（SM 1.12 现代化重构版） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无编译期扩展硬依赖 |
| **可选协同依赖** | [`ANNE-SRV-43` (`confoglcompmod`)](../confoglcompmod/README.md)（运行期响应 `sm_forcematch <cfg>` 加载对应 `cfg/cfgogl/<cfg>/` 模式配置） |
| **关联模块** | [`ANNE-SRV-37` (`player_count_unload_mode`)](../player_count_unload_mode/README.md) · [`ANNE-SRV-41` (`linux_auto_restart`)](../linux_auto_restart/README.md) · [`ANNE-SRV-43` (`confoglcompmod`)](../confoglcompmod/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（解压覆盖至 `left4dead2/` 目录） | [`ANNE-SRV-42-confogl_autoloader.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-42-confogl_autoloader.zip) |
| **预编译二进制 (`confogl_autoloader.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`confogl_autoloader.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/confogl_autoloader/confogl_autoloader.smx) |
| **插件源码 (`confogl_autoloader.sp`)** | 代码审阅或二次开发 | [`confogl_autoloader.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/confogl_autoloader/confogl_autoloader.sp) |

## 核心功能与现代化改进说明

为什么不能简单地在 `server.cfg` 里直接写死 `sm_forcematch AnneHappy`？因为 L4D2 每次过关换图都会重新执行 `server.cfg`！如果在 `server.cfg` 直接写死 `sm_forcematch AnneHappy`，玩家投票切到 `Alone`、`AllCharger`、`ZoneMod` 或其他模式后，下一关一换图就会被强行刷回默认模式。

`confogl_autoloader` 提供了幂等的冷启动守卫命令 `sm_startmode`：

1. **基于 `sv_tags` 的换图幂等保护**：
   - 当 `server.cfg` 执行 `sm_startmode` 时，插件读取当前 `sv_tags` 并与 `sm_autoload_skip_tags` 中的模式标签列表逐项比对（修复了旧版 `StrContains` 返回 `-1`/`0` 布尔取反判断缺陷）。
   - 若服务器已处于任一激活模式（如 `sv_tags` 中已含 `anne`、`1vht`、`allcharger`、`alone`、`coop`、`witchparty`、`realism` 或服主自定义的对抗如 `zonemod` 标签），`sm_startmode` 静默跳过，绝不覆盖玩家当前正在游玩的模式；仅当进程刚冷启动、尚未激活任何模式时才触发 `sm_forcematch`。
2. **完全参数化 ConVar 驱动（`sm_autoload_default_cfg`）**：
   - 默认加载配置由 `sm_autoload_default_cfg` 控制（默认 `"AnneHappy"`），服主可在 `cfg/sourcemod/confogl_autoloader.cfg` 中改为 `"ZoneMod"`、`"Apex"` 或任意自定义 `cfgogl` 配置名，并附带命令参数安全过滤防注入。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-42-confogl_autoloader.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-42-confogl_autoloader.zip)，解压覆盖至服务端 `left4dead2/` 目录（确保已安装 [`ANNE-SRV-43` (`confoglcompmod`)](../confoglcompmod/README.md)）。
2. **接入 `server.cfg`**：在 `left4dead2/cfg/server.cfg` 末尾添加一行：
   ```cfg
   sm_startmode
   ```
   并在首次启动生成的 `cfg/sourcemod/confogl_autoloader.cfg` 中按需设置 `sm_autoload_default_cfg`（如 `"AnneHappy"` 或 `"ZoneMod"`）及 `sm_autoload_skip_tags`。
3. **加载生效**：重启服务器或执行 `sm plugins load confogl_autoloader`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 权限 | 说明（核验自 `confogl_autoloader.sp`） |
| --- | --- | --- |
| `sm_autoload_default_cfg` | `"AnneHappy"` | 冷启动未检测到已激活模式标签时，通过 `sm_forcematch` 自动加载的目标 Confogl 配置名 |
| `sm_autoload_skip_tags` | `"anne,1vht,allcharger,alone,coop,witchparty,realism"` | 逗号分隔的 `sv_tags` 模式关键字列表；若当前 `sv_tags` 命中其中任一词则跳过自动加载 |
| `confogl_loader_ver` | `"1.1.0"` | 插件版本号标识（只读） |
| `sm_startmode` | `ADMFLAG_CONFIG` / 服务端控制台 | 检查当前 `sv_tags`，若无已激活模式则立即加载 `sm_autoload_default_cfg`（推荐写入 `server.cfg`） |
