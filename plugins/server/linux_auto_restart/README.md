# [ANNE-SRV-41] Linux 空服自动重启与 Accelerator 崩溃报告抑制 (`linux_auto_restart`)

> **定位**：专为 Linux SRCDS 守护进程（Docker / systemd / `-autoupdate` 循环脚本）设计的空服内存回收与平滑自重启插件：当最后一名真人玩家断线离服并在宽限期后仍无人进入时自动重启服务端进程，同时联动 `Accelerator` 避免产生虚假崩溃报告。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-41` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/linux_auto_restart`） |
| **当前版本** | `0.6` |
| **作者 / 来源** | Dragokas, Harry Potter, fdxx, `AnneHappy` · Anne 运维增强版 |
| **编译平台** | **仅 Linux (`Linux x86 SRCDS`)**（`smx-linux-only` \| `spcomp64 1.12.0.7263` \| 依赖 Linux SRCDS 外部进程拉起机制） |
| **必需依赖** | Linux 服务端外部进程自动拉起守护（如 Docker `restart: always`、systemd `Restart=always` 或 `srcds_run` 自重启循环） |
| **可选协同依赖** | `Accelerator`（优先调用 `Accelerator_SuppressCrashReports(180)` 抑制主动 `crash` 指令触发的崩溃上报；若为不支持该 Native 的旧版 Accelerator 则自动回退先卸载扩展再重启） |
| **关联模块** | [`ANNE-SRV-40` (`updater`)](../updater/README.md) · [`ANNE-SRV-42` (`confogl_autoloader`)](../confogl_autoloader/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（解压覆盖至 Linux 服务端 `left4dead2/` 目录） | [`ANNE-SRV-41-linux_auto_restart.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-41-linux_auto_restart.zip) |
| **预编译二进制 (`linux_auto_restart.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`linux_auto_restart.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/linux_auto_restart/linux_auto_restart.smx) |
| **插件源码 (`linux_auto_restart.sp`)** | 代码审阅或二次开发 | [`linux_auto_restart.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/linux_auto_restart/linux_auto_restart.sp) |

## 核心功能与平台注意事项

> **⚠️ 平台限制警告**：本插件通过剥离引擎 `crash` 命令的 `FCVAR_CHEAT` 标志并执行 `crash` 使 `srcds_linux` 立即退出、交由宿主机守护进程干净拉起新进程（从而彻底清空长时间运行三方图累积的实体/字符串表内存碎片，并使热更新后的扩展/GameData 生效）。**请勿在无自动重启守护的裸进程或 Windows 本地服上安装！**

1. **精准空服检测与防休眠卡死**：
   - 在 `player_disconnect`（`EventHookMode_Pre`）阶段过滤掉 `"BOT"` 断线，当检测到最后一名真实人类玩家正在离服时，立即临时将 `sv_hibernate_when_empty` 设为 `0`、`sb_all_bot_game` 设为 `1`，防止 SRCDS 提前进入休眠冻结定时器导致重启回调无法触发。
   - 经过 `l4d2_auto_restart_delay`（默认 `30.0s`）宽限期后再次复核：若期间有新玩家连入则自动取消本次重启并记录日志；确认仍无真人在线才执行重启。
2. **Anne 定制 `Accelerator_SuppressCrashReports` 无损抑制**：
   - 传统空服重启插件通过强行执行 `sm exts unload` 卸载 Accelerator 来避免刷爆 Throttle 崩溃日志面板，容易在卸载瞬间引发二次异常。
   - 本版本通过 `#undef REQUIRE_EXTENSIONS` 软检测 `Accelerator_SuppressCrashReports` Native：若可用，优雅开启 `180` 秒崩溃报告忽略窗口再触发重启；仅当宿主机运行旧版无此接口的 Accelerator 时才安全回退至自动解析扩展序号并执行 `sm exts unload`。
3. **按日归档运维审计日志**：
   - 所有空服倒计时触发、因新玩家进入取消重启及管理员手动 `!restart` 操作均按日期写入 `addons/sourcemod/logs/YYYYMMDD_logging.log`。

## 安装方法

1. 确认你的 **Linux L4D2 服务端** 已配置进程退出自动拉起（如 `srcds_run` 循环、Docker `--restart unless-stopped` 或 `systemd`），且如配合冷启动自动载入默认模式可同时安装 [`ANNE-SRV-42` (`confogl_autoloader`)](../confogl_autoloader/README.md)。
2. 下载 [`ANNE-SRV-41-linux_auto_restart.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-41-linux_auto_restart.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load linux_auto_restart`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 权限 | 说明（核验自 `linux_auto_restart.sp`） |
| --- | --- | --- |
| `l4d2_auto_restart_delay` | `"30.0"` | 最后一名真人离开服务器后的重启等待宽限期（秒；期间若有真人重连则自动中止重启） |
| `l4d2_auto_restart_version` | `"0.6"` | 插件版本号标识（只读） |
| `sm_restart` / `sm_crash` | `ADMFLAG_ROOT` (`z`) | 游戏内最高权限服主手动立即触发服务端安全重启（记录操作人至日志） |
