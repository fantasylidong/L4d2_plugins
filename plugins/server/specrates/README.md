# [ANNE-SRV-32] 旁观与战役分级带宽降频控制器 (`specrates`)

> **定位**：面向 L4D2 高 Tick（100Tick / 128Tick）多特合作与药役对抗服的每客户端带宽与更新率分级治理插件，支持按旁观人数、中转入口与玩家积分自动分档调节 `rate` / `cl_cmdrate` / `cl_updaterate` 及战役 `nb_update_frequency`。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-32` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/specrates`） |
| **当前版本** | `2.0.3`（源码构建标识 `2.0.3-coop-bandwidth-relay`） |
| **作者 / 来源** | Visor, lechuga, 东 (`merge`), `morzlee` · 社区经典深度融合增强 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无第三方扩展硬依赖（仅使用 SourceMod 官方标准库与 `sdktools`） |
| **可选协同依赖** | `ANNE-STA-01` (`l4d_stats` 玩家积分分级提频) · `ANNE-SRV-43` (`confoglcompmod` 竞技模式识别) · `caster_system`（解说员免降频） |
| **关联模块** | [`ANNE-SRV-33` (`spec_listener`)](../spec_listener/README.md) · [`ANNE-SRV-34` (`spec_target_memory`)](../spec_target_memory/README.md) · [`ANNE-SRV-43` (`confoglcompmod`)](../confoglcompmod/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、公共 `.inc` 与 6 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-32-specrates.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-32-specrates.zip) |
| **预编译二进制 (`specrates.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`specrates.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/specrates/specrates.smx) |
| **插件源码 (`specrates.sp`)** | 代码审阅或二次开发 | [`specrates.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/specrates/specrates.sp) |
| **公共头文件 (`specrates.inc`)** | 供其他插件调用 `SetStatusRates` / `GetStatusRates` Native | [`specrates.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/specrates.inc) |
| **多语言翻译 (`specrates.phrases.txt`)** | 基础翻译文件（完整 `chi/zho/jp/ko/vi` 多语种见 `.zip` 包） | [`specrates.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/specrates.phrases.txt) |

## 核心功能与 Anne 定制增强说明

在高 Tick（100Tick）满人多特或热门对抗服中，大量旁观者以及普通 PvE 战役房间中的高刷小尸群会产生巨大的快照出站带宽（Snapshot Choke）与 CPU 序列化开销。`specrates` 在原版旁观降频基础上融合了三大 Anne 生产环境优化：

1. **旁观席分级与人数阈值熔断**：
   - 当旁观席人数超过 `specrates_fulltickspecnum`（默认 `4` 人）或开启 `specrates_force_spec` 时，普通旁观者自动降为 `30Tick` 更新率以保护对局内生还者/特感带宽；管理员与已注册解说（`caster_system`）自动豁免或保持高档位。
   - 积分达标（`>= 300,000`）的高活跃玩家可通过 `!specrates` 手动申请 `60Tick` 观战帧率；管理员可通过 `!adminrates` 切换对局 `128Tick` / 旁观 `100Tick`。
2. **中转入口旁观限流（Relay Spectator Limit）**：
   - 开启 `specrates_relay_spec_limit 1` 时，自动识别经转发/中转节点接入的非管理员旁观客户端并限制为 `30Tick`，避免宝贵的中转线路带宽被旁观流量挤占。
3. **PvE 战役模式按积分分级与动态 `nb_update_frequency` 联动**：
   - 当服务器运行非竞技 PvE 战役模式且开启 `specrates_coop_limit_enable` 时，结合 `l4d_stats` 积分自动分档授予 `30 / 60 / 100 Tick` 网络参数（未安装 `l4d_stats` 时安全降级不会报错）。
   - 同时根据对局内是否存在管理员或达标高分玩家，在 `specrates_coop_nb_default`（`0.1`）与 `specrates_coop_nb_high`（`0.024`）之间动态切换小尸 NextBot 更新频率 `nb_update_frequency`，兼顾空载/新手服省资源与熟手局高响应。
4. **标准 Native 接口导出**：
   - 注册 `specrates` 插件库，对外提供 `SetStatusRates` 与 `GetStatusRates` Native（声明于 `include/specrates.inc`），允许其他服管模块按需临时启停或查询指定客户端的限频状态。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-32-specrates.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-32-specrates.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **单文件手动安装**：
   - 将 `specrates.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `translations/` 下的 `specrates.phrases.txt`（及 `chi/`、`zho/`、`jp/`、`ko/`、`vi/` 子目录同名文件）放入 `left4dead2/addons/sourcemod/translations/`。
3. **加载生效**：重启服务器或执行 `sm plugins load specrates`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `specrates.sp`） |
| --- | --- | --- |
| `specrates_fulltickspecnum` | `"4"` | 旁观人数超过该值后（除管理员与解说外），其余旁观者统一降为 `30Tick`（无视积分） |
| `specrates_force_spec` | `"0"` | 强制旁观限频开关（`1` = 普通旁观统一 `30Tick`，管理员/解说旁观 `60Tick`，对局内不受影响） |
| `specrates_coop_limit_enable` | `"1"` | 开启后在全部 PvE 战役模式按积分分级限制非管理员 `tick/rate` 并动态调节 `nb_update_frequency` |
| `specrates_coop_mid_score` | `"100000"` | 战役模式非管理员达到 `60Tick` 以及触发提升 `nb_update_frequency` 所需的最低积分（`>=`） |
| `specrates_coop_high_score` | `"1000000"` | 战役模式非管理员达到 `100Tick` 所需的最低积分（`>=`） |
| `specrates_coop_nb_default` | `"0.1"` | 战役模式对局内无管理员且无达标高分玩家时恢复的 `nb_update_frequency` 默认值 |
| `specrates_coop_nb_high` | `"0.024"` | 战役模式对局内有管理员或达标高分玩家时设置的 `nb_update_frequency` 高精度值 |
| `specrates_relay_spec_limit` | `"1"` | 开启后经中转入口连接的旁观者强制 `30Tick`（管理员例外） |
| `sm_specrates` (`!specrates`) | 玩家指令 | 当玩家积分 `>= 300,000` 且未触发人数熔断时，手动将旁观档位切换至 `60Tick` |
| `sm_adminrates` (`!adminrates`) | 管理员指令 | 管理员手动提升自身速率档位（对局内 `128Tick` / 旁观 `100Tick`） |
