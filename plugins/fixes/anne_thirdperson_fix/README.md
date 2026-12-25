# [ANNE-FIX-09] 药役对抗基底第三人称越肩视角解锁修复 (`anne_thirdperson_fix`)

> 一句话定位：针对以 `mp_gamemode "versus"` 为底层运行模式的多特合作/药役服务器（如 `AnneHappy`、`AllCharger`、`Alone`），通过仅向请求开启第三人称的生还者客户端定向复制伪造的 `mp_gamemode "coop"`，突破客户端引擎对对抗模式禁用 `thirdpersonshoulder` 的硬锁，同时丝毫不影响真实对抗配置。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-09` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/anne_thirdperson_fix`） |
| **插件文件名** | `l4d2_anne_thirdperson_fix.sp` → `l4d2_anne_thirdperson_fix.smx` |
| **当前版本** | `1.4.0` |
| **作者 / 来源** | `morzlee` (`AnneHappy`) · 原创自研 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | 纯 SourcePawn 实现，零外部扩展与零 GameData 依赖 |
| **配套联动** | [`ANNE-FIX-10` 客户端第三人称状态检测库 (`thirdperson_detect`)](../thirdperson_detect/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录） | [`ANNE-FIX-09-anne_thirdperson_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-09-anne_thirdperson_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_anne_thirdperson_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/anne_thirdperson_fix/l4d2_anne_thirdperson_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_anne_thirdperson_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/anne_thirdperson_fix/l4d2_anne_thirdperson_fix.sp) |

## 核心功能与 Anne 增强说明

1. **解决药役（Versus 基底合作多特）无法开启第三人称的痛点**：
   - L4D2 客户端内置硬编码检查：只要服务端同步的 `mp_gamemode` 为 `versus`，客户端控制台执行 `thirdpersonshoulder` 就会被强制锁定回第一人称。
   - 许多药役/单人多特模式（`AnneHappy`、`1vHunters`、`Alone` 等）必须以 `versus` 作为底层模式才能加载竞技插件与计分框架，导致喜爱第三人称近战/跳舞的玩家无法切视角。
2. **按客户端按需定向复制（`ConVar.ReplicateToClient`）**：
   - 服务端自身的真实 `mp_gamemode` 始终保持 `versus` 不变，不影响任何服务端插件逻辑！
   - 仅当当前配置名 `l4d_ready_cfg_name` 命中白名单片段（或将白名单置空对全配置生效），且存活生还者主动输入 `!tp` / `!3rd` 时，才向**该名玩家单个客户端**下发 `mp_gamemode="coop"` 并延迟 `0.1s` 触发客户端 `thirdpersonshoulder`；当该玩家关闭第三人称、阵亡、切旁观/特感、回合结束或卸载插件时，立即向其还原真实的 `mp_gamemode`。

## 安装方法

1. 下载 [`ANNE-FIX-09-anne_thirdperson_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-09-anne_thirdperson_fix.zip) 解压至 `left4dead2/`（或将 `l4d2_anne_thirdperson_fix.smx` 放入 `addons/sourcemod/plugins/`）。
2. 注意配置匹配规则：
   - 若服务器安装了 `ReadyUp`（存在 `l4d_ready_cfg_name`），默认仅在配置名包含 `AnneHappy,AllCharger,WitchParty,Alone,1vHunters` 时启用，确保同服切换到 ZoneMod 真人对抗时自动严禁第三人称！
   - 若希望在所有 ReadyUp 配置下均允许 `!tp`，可在配置中设置 `l4d2_anne_thirdperson_fix_cfg_names ""`。
3. 若同时安装了 [`ANNE-FIX-10` `ThirdPersonShoulder_Detect`](../thirdperson_detect/README.md)，建议同步设置 `thirdpersonshoulder_detect_allow_versus 1` 以便麦克风图标/跳舞等插件正确获知视角状态。

## 核心参数与指令（ConVars & Commands）

### ConVars

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_anne_thirdperson_fix_enabled` | `1` | 插件总开关（`0`=关闭，`1`=当配置名匹配时启用） |
| `l4d2_anne_thirdperson_fix_commands` | `1` | 是否开放 `!tp` / `!third` 等玩家视角切换聊天指令（`0`=关闭，`1`=开启） |
| `l4d2_anne_thirdperson_fix_spoof_gamemode` | `1` | 在 `versus` 基底下开启 `!tp` 前是否向该客户端单播伪造 `mp_gamemode` |
| `l4d2_anne_thirdperson_fix_fake_gamemode` | `"coop"` | 仅向开启 `!tp` 的生还者客户端单播的伪造模式名 |
| `l4d2_anne_thirdperson_fix_cfg_names` | `"AnneHappy,AllCharger,WitchParty,Alone,1vHunters"` | 允许启用第三人称的 `l4d_ready_cfg_name` 逗号分隔子串白名单（设为空字符串 `""` 则匹配所有非空配置名） |
| `l4d2_anne_thirdperson_fix_debug` | `0` | 是否在服务端控制台打印客户端 `mp_gamemode` 伪造与还原调试日志 |

### 玩家与管理员指令

| 指令 | 权限要求 | 说明 |
| --- | --- | --- |
| `!tp` / `!third` / `!thirdperson` / `!3rd` | 存活生还者 | 一键切换第三人称越肩视角开/关 |
| `!3rdon` / `!3rdoff` | 存活生还者 | 显式开启 / 关闭第三人称越肩视角 |
| `sm_anne_thirdperson_status` | `ADMFLAG_ROOT` (`z`) | 查看当前激活状态、真实/伪造模式名、当前 `l4d_ready_cfg_name` 及开启第三人称的人数 |
