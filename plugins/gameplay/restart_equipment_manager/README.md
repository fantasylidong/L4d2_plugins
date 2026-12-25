# [ANNE-GP-43] 多人服团灭重开装备按 UserId 精准恢复管理器 (`restart_equipment_manager`)

> 一句话定位：修复 5+ 多人服、同角色克隆或中途使用 `!csm` 换角后，战役团灭重开时引擎按“角色索引”恢复存档导致多人武器装备错位、共享或丢失的底层缺陷。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-43` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/restart_equipment_manager`） |
| **当前版本** | `1.0.1` |
| **作者 / 来源** | sorallll, Easy, DeepSeek, AnneHappy (东) · 独立解耦与空指针安全加固版 |
| **编译平台** | 跨平台（`Linux / Windows` 含双端签名与内存补丁 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `dhooks`、`sourcescramble`、配套 [`gamedata/l4d2_restart_equipment_manager.txt`](../../../gamedata/l4d2_restart_equipment_manager.txt) |
| **可选联动** | [`ANNE-GP-41` (`survivor_identity_select`)](../survivor_identity_select/README.md) · [`ANNE-GP-42` (`survivor_identity_manager`)](../survivor_identity_manager/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含 `.smx` 与双端 `gamedata`，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-43-restart_equipment_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-43-restart_equipment_manager.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_restart_equipment_manager.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/restart_equipment_manager/l4d2_restart_equipment_manager.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_restart_equipment_manager.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/restart_equipment_manager/l4d2_restart_equipment_manager.sp) |
| **配套签名 (`gamedata` Raw)** | Linux / Windows 双端 `CDirector::Restart` / `PlayerSaveData::Restore` 签名与补丁字节 | [`l4d2_restart_equipment_manager.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_restart_equipment_manager.txt) |

## 核心功能与解耦架构说明

- **为什么多人服与换角服必须安装本插件**：
  - L4D2 引擎在过关后发生团灭重开（`CDirector::Restart`）时，原生仅支持最多 4 个 Bot 恢复槽位，且默认按生还者 `m_survivorCharacter`（角色枚举索引）去匹配上一关保存的 `PlayerSaveData`。
  - 在 5+ 多人同角克隆或玩家中途通过 [`ANNE-GP-41` (`!csm`)](../survivor_identity_select/README.md) 更换角色后，原生逻辑会导致两名同角玩家共用同一份存档、换角玩家的过关主武器跑到别人手里、或者第 5+ 名生还者 Bot 重开后变成白板空手。
- **UserId 精确绑定 + 空闲存档池智能兜底**：
  - 通过 `SourceScramble` 内存补丁解除重开最大恢复 Bot 数量限制并改写 `RestoreByUserId` 分支，同时使用 `DHooks` 拦截 `CDirector::Restart`、`CTerrorPlayer::TransitionRestore` 与 `PlayerSaveData::Restore`。
  - 优先按每位真人玩家的唯一 `UserId` 精准找回自己上一关携带的枪械、投掷物、医疗包与血量数据；对于中途新生成或无专属 `UserId` 记录的 Bot，按角色索引或模型名（`l4d2_restart_equipment_manager_choose_bot_data`）从尚未被认领的空闲存档池中智能分配装备。
- **Anne `1.0.1` 稳定性加固**：补齐了空指针校验与换图阶段残留 `KeyValues` 句柄清理，彻底消除异常换图时的内存泄漏与崩溃隐患。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-43-restart_equipment_manager.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-43-restart_equipment_manager.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：
   - 确保服务端已安装 `dhooks`（SourceMod 1.12 自带）与 `sourcescramble` 扩展。
   - 将 `l4d2_restart_equipment_manager.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `l4d2_restart_equipment_manager.txt` 放入 `left4dead2/addons/sourcemod/gamedata/`。
3. 重启服务器或执行 `sm plugins load l4d2_restart_equipment_manager`。

## 核心参数与指令（ConVars & Forwards）

| 参数 / Forward | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `l4d2_restart_equipment_manager_enabled` | `"1"` (`0 ~ 1`) | 是否开启团灭重开时按 `UserId` 精准接管与恢复过关武器物资（`1` = 开启，`0` = 关闭） |
| `l4d2_restart_equipment_manager_choose_bot_data` | `"1"` (`0 ~ 1`) | 重开后无直接 `UserId` 存档的 Bot 如何从空闲池匹配存档（`0` = 按模型路径匹配，`1` = 按生还者角色枚举匹配） |
| `l4d2_restart_equipment_manager_debug` | `"0"` (`0 ~ 1`) | 是否输出团灭重开存档池扫描与 `UserId` 分配明细日志 |
