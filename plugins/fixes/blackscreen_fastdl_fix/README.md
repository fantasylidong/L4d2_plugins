# [ANNE-FIX-11] 进服黑屏与分阶段增量 FastDL 下载优化 (`blackscreen_fastdl_fix`)

> 一句话定位：将服务器自定义 FastDL 资源拆分为“首次进服必下高优清单”与“章节过关换图洗牌增量批次清单”，彻底解决一次性向 `downloadables` 字符串表塞入上百个材质/音效/模型导致新进服玩家长时间黑屏卡死或断连的顽疾。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-11` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/blackscreen_fastdl_fix`） |
| **插件文件名** | `l4d2_blackscreen_fix.sp` → `l4d2_blackscreen_fix.smx` |
| **当前版本** | `1.3.0` |
| **作者 / 来源** | BHaType, Dragokas, AnneHappy · Anne 增量洗牌分批版 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | SourceMod 内置 `sdktools` |
| **数据配置** | `addons/sourcemod/data/restrict_strings.cfg`（首连高优清单）与 `addons/sourcemod/data/deferred_strings.cfg`（换图分批清单，包内附 `.example` 模板） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与两份 `.cfg.example` 模板，解压至 `left4dead2/`） | [`ANNE-FIX-11-blackscreen_fastdl_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-11-blackscreen_fastdl_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_blackscreen_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/blackscreen_fastdl_fix/l4d2_blackscreen_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_blackscreen_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/blackscreen_fastdl_fix/l4d2_blackscreen_fix.sp) |
| **高优列表模板 (`.example` Raw)** | 改名为 `addons/sourcemod/data/restrict_strings.cfg` | [`restrict_strings.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/blackscreen_fastdl_fix/restrict_strings.cfg.example) |
| **延迟分批模板 (`.example` Raw)** | 改名为 `addons/sourcemod/data/deferred_strings.cfg` | [`deferred_strings.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/blackscreen_fastdl_fix/deferred_strings.cfg.example) |

## 核心功能与 Anne 增强说明

1. **为什么大量 FastDL 资源会引发客户端进服黑屏？**
   - 当服务器同时开启击中图标（HitIcon）、击杀音效（HitSound）、自定义跳舞模型（Fortnite Emotes）与数十顶装饰帽子时，若在 `OnMapStart` 一次性向 `downloadables` 表塞入全部数百个文件，首次连接且本地无缓存的玩家在加载进度条末尾会遭遇长时间假死黑屏甚至连接超时。
2. **Anne `1.3.0` 双级增量洗牌（Additive Staged FastDL）策略**：
   - **阶段一（开局 `OnMapStart` 轻量秒进）**：仅加载 `addons/sourcemod/data/restrict_strings.cfg` 中体积小、高频刚需的优先文件（例如基础命中音效/准星反馈材质），让新玩家秒进服务器正常开局。
   - **阶段二（过关 `map_transition` / `changelevel` 增量预热）**：将体积较大的可选资源列入 `addons/sourcemod/data/deferred_strings.cfg`，按 `sm_fixscreen_deferred_group_count`（默认分为 `8` 组）进行无放回随机洗牌（且确保跨轮重洗时首组不与上一张图的末组重复），每次真换图仅追加 1 组可选资源与跳舞动作模型，把下载耗时无感平摊到每次过关读条的 2~3 秒内！

## 安装方法

1. 下载 [`ANNE-FIX-11-blackscreen_fastdl_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-11-blackscreen_fastdl_fix.zip)，解压至服务端 `left4dead2/` 目录。
2. 进入 `left4dead2/addons/sourcemod/data/`：
   - 将 `restrict_strings.cfg.example` 复制为 `restrict_strings.cfg`，填入希望玩家首次进服即下载的优先文件路径（每行一个相对 `left4dead2/` 的路径，`//` 开头为注释）；
   - 将 `deferred_strings.cfg.example` 复制为 `deferred_strings.cfg`，填入希望平摊到每次换图分批下载的大体积资源路径。
3. 重启服务器或执行 `sm plugins load l4d2_blackscreen_fix`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `sm_fixscreen_deferred_group_count` | `8` (`0 ~ 128`) | 将 `deferred_strings.cfg` 拆分为多少个随机批次组，每次过关换图追加下载其中 1 组（设为 `0` 则禁用延迟分批下载） |
| `sm_get_restricted_strings` | `ADMFLAG_ROOT` (`z`) | 在控制台列出当前 `restrict_strings.cfg` 中登记的全部首连优先下载文件清单 |
