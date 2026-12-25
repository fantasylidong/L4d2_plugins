# [ANNE-SRV-40] SteamWorks 插件在线热更新核心与多源清单加载器 (`updater`)

> **定位**：包含 **Anne 版本缓存持久化增强版 `updater.smx`** 与 **脱敏配置驱动的多源自动订阅加载器 `autoupdate.smx`** 的双插件套件，彻底替代旧版硬编码域名的多份 `autoupdate_*.sp`，默认零外部请求。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-40` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/updater`） |
| **当前版本** | `1.3.4-anne.1`（`updater.smx` `1.3.4-anne.1` + `autoupdate.smx` `1.1.0`） |
| **作者 / 来源** | GoD-Tony, Tk (`/id/Teamkiller324`), 东 (`fantasylidong`), `AnneHappy` · 深度重构与脱敏合一版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `SteamWorks`（使用 `SteamWorks_WriteHTTPResponseBodyToFile` 执行支持 HTTPS 的非阻塞清单拉取与文件更新） |
| **可选协同依赖** | 自建 HTTP(S) Updater SMC 清单服务器（需显式开启 `sm_autoupdate_enable 1`） |
| **关联模块** | [`ANNE-SRV-41` (`linux_auto_restart`)](../linux_auto_restart/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `updater.smx` + `autoupdate.smx`、公共 `updater.inc` 与多源配置模板，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-40-updater.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-40-updater.zip) |
| **热更核心二进制 (`updater.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`updater.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/updater/updater.smx) |
| **多源订阅器二进制 (`autoupdate.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`autoupdate.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/updater/autoupdate.smx) |
| **热更核心源码 (`updater.sp`)** | 核心框架入口源码（子模块位于同目录 `updater/*.sp`） | [`updater.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/updater/updater.sp) |
| **多源订阅器源码 (`autoupdate.sp`)** | ConVar / 配置文件驱动加载器源码 | [`autoupdate.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/updater/autoupdate.sp) |
| **公共头文件 (`updater.inc`)** | 供第三方业务插件调用 `Updater_AddPlugin` 等 Native/Forward | [`updater.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/updater.inc) |
| **多源配置模板 (`autoupdate_urls.txt.example`)** | 多清单 URL 列表参考模板（重命名为 `addons/sourcemod/configs/autoupdate_urls.txt`） | [`autoupdate_urls.txt.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/updater/autoupdate_urls.txt.example) |

## 核心功能与 Anne 增强 / 脱敏重构说明

1. **Anne `1.3.4-anne.1` 持久化清单版本缓存（`updater/versioncache.sp`）**：
   - 原版 Updater 仅对比调用者插件编译写死的 `myinfo.version`，导致通过同一个外部订阅器热更综合资源包（配置、地图 Stripper 或未重编版本号的多插件合集）时会陷入每次重启重复下载。
   - Anne 版引入原子写盘 + `.backup` 自动恢复的 `addons/sourcemod/data/updater_versions.txt` 版本缓存，并对清单 URL 采用双哈希（`djb2 + sdbm` -> `url_xxxxxxxx_xxxxxxxx`）脱敏存储键名，既不在磁盘缓存明文暴露私有更新源 URL，又能精确记住每个清单上次成功安装的版本号。
   - 同时移除上游 Updater 对自身旧官方源的自更新注册，防止上游归档源意外覆盖定制构建。
2. **单插件多 URL 订阅支持（`PluginUrlToIndex`）与统一 `autoupdate.smx`**：
   - 旧仓库曾为了同时订阅多套更新清单而拆分出多份硬编码 `#define UPDATE_URL` 的 `autoupdate*.sp` 变体。
   - 本版在 `updater/plugins.sp` 中支持同一插件句柄按 `(plugin, url)` 注册多条独立更新任务，并由全新的统一版 `autoupdate.smx` 接管：
     - **完全移除所有硬编码域名**，`sm_autoupdate_enable` 默认为 `"0"`，`sm_autoupdate_url` 默认为 `""`。
     - 同时支持通过 `sm_autoupdate_url` 指定主清单 URL，以及通过 `addons/sourcemod/configs/autoupdate_urls.txt` 一行一条批量挂载任意数量的更新清单源（支持 `#` / `//` / `;` 注释与 `sm_autoupdate_reload` 在线热重载）。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-40-updater.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-40-updater.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **按需配置自建更新源**（若仅作为被动库供其他自带更新源的插件调用，只需启用 `updater.smx`，无需开启 `autoupdate`）：
   - 在 `cfg/sourcemod/autoupdate.cfg` 中设置 `sm_autoupdate_enable "1"`。
   - 单源场景可直接填写 `sm_autoupdate_url "https://your-domain.example/updater_manifest.txt"`；多源场景可将 `addons/sourcemod/configs/autoupdate_urls.txt.example` 复制为 `autoupdate_urls.txt` 并每行填入一个清单 URL。
3. **加载生效**：重启服务器，或执行 `sm plugins load updater` 与 `sm plugins load autoupdate`。

## 参数与指令清单（ConVars & Commands）

### 1. 热更新核心（`updater.smx`）

| 参数 / 指令名称 | 默认值 / 权限 | 说明（核验自 `updater.sp`） |
| --- | --- | --- |
| `sm_updater` | `"2"` | 更新行为模式：`1` = 仅在 `logs/Updater.log` 记录有新版本通知；`2` = 自动下载并覆盖更新文件；`3` = 下载二进制并包含源码文件 |
| `sm_updater_version` | `"1.3.4-anne.1"` | Updater 核心版本号（只读锁定） |
| `sm_updater_check` | `ADMFLAG_RCON` | 手动触发一次全量更新检查（带每小时 1 次节流保护） |
| `sm_updater_forcecheck` | `ADMFLAG_RCON` | 忽略 1 小时冷却限制，立即强制检查所有已注册清单的更新 |
| `sm_updater_status` | `ADMFLAG_RCON` | 查看当前已挂载到 Updater 监控队列的插件列表与距上次检查的分钟数 |

### 2. 多源清单订阅加载器（`autoupdate.smx`）

| 参数 / 指令名称 | 默认值 / 权限 | 说明（核验自 `autoupdate.sp`） |
| --- | --- | --- |
| `sm_autoupdate_enable` | `"0"` | 是否启用自动向 Updater 注册更新清单 URL（默认 `0` 关闭；设为 `1` 启用） |
| `sm_autoupdate_url` | `""` | 主更新清单 HTTP(S) URL（留空则不注册主 URL，可单独或配合列表文件使用） |
| `sm_autoupdate_file` | `"configs/autoupdate_urls.txt"` | 相对于 `addons/sourcemod/` 的多清单 URL 列表文件路径（每行一个 URL） |
| `sm_autoupdate_forcecheck_on_start` | `"1"` | 服务端启动首次完成清单注册后是否自动触发一次 `sm_updater_forcecheck`（`1/0`） |
| `sm_autoupdate_reload` | `ADMFLAG_RCON` | 在线重载 `sm_autoupdate_*` 与 `autoupdate_urls.txt` 清单列表并立即触发更新检查 |
