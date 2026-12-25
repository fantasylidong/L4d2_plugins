# [ANNE-FIX-01] Anne 实体压力安全清理器 (`anne_entity_cleaner`)

> 一句话定位：基于真实占用 Edict 水位阈值的渐进式残留实体回收与 Top-20 实体类名诊断插件，在多特高负载服务器中防止 `ED_Alloc: no free edicts` 崩服，同时绝不误删地图机关与玩家近距物资。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-01` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/anne_entity_cleaner`） |
| **插件文件名** | `anne_entity_cleaner.sp` → `anne_entity_cleaner.smx` |
| **当前版本** | `1.2.0` |
| **作者 / 来源** | Anne (`morzlee`) · 原创自研 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | SourceMod 内置 `sdktools`、`sdkhooks`（无第三方扩展依赖） |
| **配置文件** | 自动生成 `cfg/sourcemod/anne_entity_cleaner.cfg`；审计日志写入 `addons/sourcemod/logs/anne_entity_cleaner.log` |
| **关联推荐** | [`ANNE-FIX-07` 三方图补给柜过量展示模型预裁剪](../supply_box_fix/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录即可） | [`ANNE-FIX-01-anne_entity_cleaner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-01-anne_entity_cleaner.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更新（放入 `addons/sourcemod/plugins/`） | [`anne_entity_cleaner.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/anne_entity_cleaner/anne_entity_cleaner.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`anne_entity_cleaner.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/anne_entity_cleaner/anne_entity_cleaner.sp) |

## 核心功能与 Anne 增强说明

1. **严格白名单追踪，绝不暴力扫图**：
   - 与传统无差别清理 `prop_*` / 投掷物 / 特效导致三方图卡关的清理插件不同，本插件仅通过紧凑追踪表（`O(tracked)` 复杂度）登记三类明确安全的运行时残留物：
     1. `l4d_random_beam_item` 装饰性物品光束（`beam_spotlight`）；
     2. 已确认死亡的普通感染者残留尸体（`infected`，校验 `m_lifeState >= 2` 且 `m_iHealth <= 0`）；
     3. 生还者丢弃的常规无主枪械/补给（精确匹配 26 类常规武器名，排除 `*_spawn`、近战/电锯、汽油桶等携带物与自定义地图实体）。
2. **多重失败闭锁（Fail-Closed）安全守卫**：
   - 任何带有 HammerID（`m_iHammerID > 0`）、`targetname`（光束除外）、`globalname`、归属者（`m_hOwnerEntity` / `m_hOwner`）或父子挂载关系（`m_pParent` / `m_hMoveParent` / `m_pChild`）的实体一律永久豁免。
   - 距离任何生还者（含倒地/阵亡待复活位置）或真人特感 `anne_entity_cleaner_distance`（默认 `1500` 单位）以内的实体一律豁免，防止战斗途中脚下备枪或药丸消失。
3. **双水位迟滞控制与低开销快筛**：
   - 平时 2 秒巡检一次：当引擎 `GetEntityCount()` 低于 `anne_entity_cleaner_threshold`（默认 `1800`）且未处于清理态时直接 `O(1)` 跳过全表计数；达到高水位后按 `装饰光束 → 丧尸尸体 → 远距弃枪` 优先级每次最多回收 `32` 个实体，回落至 `1700` 目标水位即停止，并在下一周期校验实际释放的 Edict 槽位数写入日志。
   - 回合结束（`round_end`）自动安全刷洗已追踪残留实体。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-FIX-01-anne_entity_cleaner.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-01-anne_entity_cleaner.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **单文件安装**：下载 [`anne_entity_cleaner.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/anne_entity_cleaner/anne_entity_cleaner.smx) 放入 `left4dead2/addons/sourcemod/plugins/`。
3. 重启服务器或执行 `sm plugins load anne_entity_cleaner`，首次加载会自动生成 `cfg/sourcemod/anne_entity_cleaner.cfg`。

## 核心参数与指令（ConVars & Commands）

### ConVars

| 参数名 | 默认值 | 范围 / 类型 | 说明 |
| --- | --- | --- | --- |
| `anne_entity_cleaner_enable` | `1` | `0 / 1` | 是否开启高压自动清理（设为 `0` 时仍保留诊断统计命令） |
| `anne_entity_cleaner_threshold` | `1800` | `128 ~ 2047` | 触发自动清理的已占用 Edict 高水位阈值 |
| `anne_entity_cleaner_target` | `1700` | `64 ~ 2046` | 清理后期望回落的目标 Edict 水位（不会绕过安全守卫强删） |
| `anne_entity_cleaner_batch` | `32` | `1 ~ 128` | 每 2 秒单轮清理允许删除的最大实体数量上限 |
| `anne_entity_cleaner_min_age` | `30` | `>= 10` (秒) | 装饰物品光束与普通丧尸尸体允许被回收的最短存活秒数 |
| `anne_entity_cleaner_drop_age` | `120` | `>= 30` (秒) | 生还者丢弃的常规武器允许被回收的最短静置秒数 |
| `anne_entity_cleaner_distance` | `1500` | `>= 500` | 玩家安全保护半径（保护生还者及真人特感周围该距离内的所有实体） |

### 管理员指令

| 指令 | 权限要求 | 说明 |
| --- | --- | --- |
| `sm_anne_entities` | `ADMFLAG_ROOT` (`z`) | 在控制台与日志输出当前地图占用 Edict 总数、可回收候选数及数量排名前 20 的实体类名分布 |
| `sm_anne_entityclean` | `ADMFLAG_ROOT` (`z`) | 手动触发一轮遵循全部安全校验的定量清理并在控制台输出快照（仅输出至控制台，不刷屏聊天框） |
