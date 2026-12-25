# [ANNE-SRV-35] 玩家网络质量秒级采样提示与可选遥测上报 (`network_quality_hint`)

> **定位**：针对多特尸潮与大快照场景突发卡顿漏检问题设计的 1 秒滑动窗口网络质量监测插件：为玩家提供 `!net` / `!ping` / `!loss` 自助诊断与连续异常提醒，并支持**默认关闭、需显式配置**的可选 SteamWorks HTTP 质量摘要上报。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-35` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/network_quality_hint`） |
| **当前版本** | `1.1.7` |
| **作者 / 来源** | Anne · 原创自研（已做公开发布脱敏与默认零上报改造） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `SteamWorks`（编译期头文件绑定；运行期本地聊天检测不强依赖 HTTP，仅在手动启用遥测上报时调用 `SteamWorks_CreateHTTPRequest`） |
| **可选协同依赖** | 自建 Web 线路列表页与连接质量接收 API（完全可选，默认均为空） |
| **关联模块** | [`ANNE-SRV-32` (`specrates`)](../specrates/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、脱敏配置模板与 6 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-35-network_quality_hint.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-35-network_quality_hint.zip) |
| **预编译二进制 (`network_quality_hint.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`network_quality_hint.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/network_quality_hint/network_quality_hint.smx) |
| **插件源码 (`network_quality_hint.sp`)** | 代码审阅或二次开发 | [`network_quality_hint.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/network_quality_hint/network_quality_hint.sp) |
| **配置模板 (`network_quality_hint.cfg.example`)** | 参考配置（放入 `cfg/sourcemod/network_quality_hint.cfg`） | [`network_quality_hint.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/cfg_sourcemod/network_quality_hint.cfg.example) |
| **多语言翻译 (`network_quality_hint.phrases.txt`)** | 基础翻译文件（完整 `chi/zho/jp/ko/vi` 多语种见 `.zip` 包） | [`network_quality_hint.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/network_quality_hint.phrases.txt) |

## 核心功能与脱敏隐私说明

1. **1 秒高频采样 + 窗口均值/峰值/P95 聚合**：
   - Source 引擎内置 `GetClientAvgLoss` / `GetClientAvgChoke` 仅为约 1 秒滑动均值，传统每隔数十秒抽样一次的做法极易漏掉尸潮刷出瞬间的突发 Choke。
   - 本插件以 `1.0s` 固定节拍在后台持续采集上/下行 Latency、入站 Loss（客户端 → 服务端真实丢包）、出站 Choke（服务端快照拥塞）及包率，在每个 `nqh_check_interval`（默认 `5s`）窗口内聚合并维护最近 128 个窗口的均值、峰值与 P95 分位数。
2. **智能防打扰本地预警与自助查询**：
   - 玩家进服后延迟 `nqh_intro_delay`（默认 `25s`）展示一次当前连接状态摘要；也可随时输入 `!net`、`!ping` 或 `!loss` 查看当前延迟、上行丢包与双方向 Choke 口径说明。
   - 仅当连续 `nqh_bad_samples` 个检测窗口超标时才向该玩家单独提示，且受 `nqh_warn_cooldown`（默认 `180s`）冷却保护，绝不全服刷屏。
3. **彻底脱敏与默认 Opt-in 遥测机制**：
   - 仓库公开版本已**完全移除所有私有域名与接口地址**：`nqh_report_enable` 默认锁定为 `"0"`，`nqh_report_url` 与 `nqh_ip_page_url` 默认均为空字符串 `""`。
   - 当 `nqh_ip_page_url` 为空时，自动隐藏聊天框中的外部切线网页引导行，开箱即作为纯本地网络质量诊断插件运行，**零外部网络请求**。
   - 若服主拥有自建切线页面或质量监控后端，可在 `cfg/sourcemod/network_quality_hint.cfg` 中自行填写 URL 并显式开启 `nqh_report_enable 1`。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-35-network_quality_hint.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-35-network_quality_hint.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **可选自定义配置**：首次加载会自动生成 `cfg/sourcemod/network_quality_hint.cfg`（亦可复制 `network_quality_hint.cfg.example` 重命名修改），按服务器线路情况调整 `nqh_ping_limit`、`nqh_loss_limit` 与 `nqh_choke_limit`。
3. **加载生效**：重启服务器或执行 `sm plugins load network_quality_hint`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `network_quality_hint.sp`） |
| --- | --- | --- |
| `nqh_enable` | `"1"` | 启用本地网络质量采样与提示（`0` 关闭 / `1` 开启） |
| `nqh_check_interval` | `"5.0"` | 本地判定窗口时长（秒，范围 `5.0~300.0`；底层每秒探测一次并在窗口内求均值） |
| `nqh_ping_limit` | `"120"` | 触发本地高延迟告警的阈值（ms，`-1` 关闭延迟告警） |
| `nqh_loss_limit` | `"2.0"` | 触发本地上行丢包告警的百分比阈值（`%`，`-1` 关闭丢包告警） |
| `nqh_choke_limit` | `"5.0"` | 触发本地快照拥塞（Choke）告警的百分比阈值（`%`，`-1` 关闭 Choke 告警） |
| `nqh_bad_samples` | `"3"` | 触发玩家聊天告警所需的连续异常窗口数（`1~20`） |
| `nqh_warn_cooldown` | `"180.0"` | 对同一玩家重复发送异常提醒的最小冷却秒数（`30.0~1800.0`） |
| `nqh_intro_delay` | `"25.0"` | 玩家进服后首次自动展示网络状态摘要的延迟秒数（`0` 关闭首次提示） |
| `nqh_ip_page_url` | `""` | 可选：自建服务器 IP/切线列表页 URL（留空则不打印网页引导；填写后自动附加 `?server=<hostname>`） |
| `nqh_report_enable` | `"0"` | 可选：是否启用 SteamWorks HTTP(S) 连接质量遥测上报（默认 `0` 关闭，需同时配置 `nqh_report_url`） |
| `nqh_report_url` | `""` | 可选：接收连接质量 POST 摘要的自建 HTTP(S) 接口地址（默认留空） |
| `nqh_report_interval` | `"600"` | 启用上报时常规周期摘要发送间隔（秒，`60~3600`；突发事件与断线立即上报） |
| `nqh_report_choke_limit` | `"20.0"` | 启用上报时触发 `choke` 异常事件上报的百分比阈值（`-1` 关闭） |
| `nqh_report_loss_limit` | `"5.0"` | 启用上报时触发 `loss` 异常事件上报的百分比阈值（`-1` 关闭） |
| `nqh_report_bad_samples` | `"1"` | 启用上报时判定进入异常事件所需的连续异常窗口数 |
| `nqh_report_recovery_samples` | `"3"` | 启用上报时判定网络恢复（`recovery`）所需的连续正常窗口数 |
| `sm_net` / `sm_ping` / `sm_loss` | 玩家指令 | 在聊天框立即查看自己当前的实时 Ping、入站丢包率与双向 Choke 状态 |
