# [FUN-04] 命中/爆头/击杀音效与准星图标反馈 Plus (`hitsound`)

> **一句话定位**：高并发散弹/冲锋枪连射不吞音的 L4D2 命中反馈增强插件——支持玩家通过 `!snd` 独立混搭**普通命中、爆头、击杀、爆头致死**四类音效与三类准星覆盖图标，原生支持 [`EXT-04` (`l4d2_reliable_sound`)](../../../extensions/l4d2_reliable_sound/README.md) 可靠单播音效通道与零下载纯音效模式。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `FUN-04` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/hitsound`） |
| **当前版本** | `2.10.0` |
| **作者 / 来源** | TsukasaSato, Hesh233 · morzlee（去重公共音效池、可靠单播声道与数据库入库重构） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无硬性第三方扩展依赖 |
| **可选增强** | • [`EXT-04` (`l4d2_reliable_sound >= 1.0.0`)](../../../extensions/l4d2_reliable_sound/README.md)：提供 `SVC_Sounds` 可靠单播通道，未安装自动回退 `EmitSoundToClient`<br>• `SRV-01` (`anne_db` / MySQL `RPG` 表)：跨服保存个人音效偏好，设 `sm_hitsound_db_enable 0` 即可纯无库运行 |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + 音效/图标套装配置 `hitsound_*.cfg` + 多语种翻译，解压至 `left4dead2/` 即可） | [`FUN-04-hitsound.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/FUN-04-hitsound.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_hitsound.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/hitsound/l4d2_hitsound.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_hitsound.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/hitsound/l4d2_hitsound.sp) |
| **配套配置模板 (`.cfg` Raw)** | 放入 `addons/sourcemod/configs/` | [`hitsound_sets.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/hitsound_sets.cfg) · [`hitsound_sounds.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/hitsound_sounds.cfg) · [`hiticon_sets.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/hiticon_sets.cfg) |

---

## 三、两种运行模式（零下载轻量服 vs FastDL 完整服）

1. **零客户端下载·纯音效轻量模式（无 FastDL 服主推荐）**：
   - 将 `sm_hitsound_pic_enable "0"`（关闭需材质包的准星覆盖图标）和 `sm_hitsound_db_enable "0"`（若未架设 MySQL，自动使用本地 `data/SoundSelect.txt` 存储偏好）。
   - 在 `configs/hitsound_sounds.cfg` 中配置 L4D2 游戏内置音效路径（如 `ui/littlereward.wav`、`physics/flesh/...`），即可实现 **0 下载进服即享清脆命中反馈**。
2. **FastDL / 资源包·全功能音效+准星图标+跨服数据库模式**：
   - 配合服务端 FastDL 下发自定义 `.mp3`/`.wav` 与 `materials/overlays/*` 准星图标材质，开启 `sm_hitsound_pic_enable "1"` 与 `sm_hitsound_db_enable "1"`（所需 SQL 列已包含在 [`configs/sql/rpg.sql`](../../../configs/sql/rpg.sql) 与增量迁移 [`configs/sql/rpg_migrations.sql`](../../../configs/sql/rpg_migrations.sql) 中）。
3. **短窗口并发合并与可靠声道**：
   - 内置 `sm_hitsound_throttle_window`（默认 `25ms`）自动将同一帧/极短窗口内霰弹多弹丸命中合并为最高优先级反馈（爆头致死 > 击杀 > 爆头 > 普通命中），保护客户端 64 静态声道池不爆音。
   - 检测到 `l4d2_reliable_sound` 时自动启用 `L4D2_EmitSoundToClientReliable`，防止公网丢包或 `sv_multiplayer_sounds` 队列溢出吃掉命中声。

---

## 四、安装步骤

1. 下载 [`FUN-04-hitsound.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/FUN-04-hitsound.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. 若服务器未配置 MySQL `rpg` 数据库，请在 `cfg/sourcemod/` 或 `server.cfg` 中添加 `sm_hitsound_db_enable 0`；若未提供覆盖图标材质下载，请添加 `sm_hitsound_pic_enable 0`。

---

## 五、指令与参数（Commands & ConVars）

### 1. 指令清单

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `!snd` | 全体玩家 | 打开个人命中音效、爆头/致死分层策略与准星图标定制菜单 |
| `sm_hitsound_reload` | `ADMFLAG_CONFIG` | 热重载 `hitsound_sets.cfg`、`hitsound_sounds.cfg` 与 `hiticon_sets.cfg` |

### 2. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sm_hitsound_enable` | `1` | 插件总开关（`1`=开启，`0`=关闭） |
| `sm_hitsound_sound_enable` | `1` | 全局命中音效开关（`1`=开启，`0`=关闭） |
| `sm_hitsound_pic_enable` | `1` | 全局准星覆盖图标总开关（无 FastDL 图标材质时请设 `0`） |
| `sm_hitsound_overlay_default` | `1` | 新玩家默认是否启用套装 1 准星图标（`1`=启用，`0`=默认关闭） |
| `sm_hitsound_showtime` | `0.3` | 准星覆盖图标持续显示秒数 |
| `sm_blast_damage_enable` | `0` | 爆炸伤害是否触发命中反馈（默认 `0` 关闭防刷屏爆音） |
| `sm_hitsound_throttle_window` | `0.025` | 多弹丸/高射速并发合并限流时间窗（秒，`0`=仅同帧合并） |
| `sm_hitsound_reliable` | `1` | 是否优先使用 `l4d2_reliable_sound` 可靠单播通道发声（`1`=是，`0`=强制普通通道） |
| `sm_hitsound_db_enable` | `1` | 是否使用 MySQL 数据库存取玩家偏好（无库服设 `0`，修改后重载插件生效） |
| `sm_hitsound_db_conf` | `"rpg"` | `databases.cfg` 中的数据库连接配置节名称 |
| `sm_hitsound_db_table` | `"RPG"` | 存储玩家音效偏好的数据表名 |
