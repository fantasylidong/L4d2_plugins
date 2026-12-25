# [ANNE-FIX-22] Hunter 飞扑机制内存补丁与空服扑人防崩 (`hunter_patch`)

> 一句话定位：基于 `SourceScramble` 0-CPU 内存补丁提供三项 Hunter 核心飞扑底层规则的强制开启/强制禁用控制（普通跳跃转高扑、地面免蹲直扑、距离加成扑伤），并顺带修复空服无真人时 AI Hunter 扑倒生还者触发 `lunge_pounce` 空事件指针崩溃的原版引擎漏洞。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-22` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/hunter_patch`） |
| **插件文件名** | `l4d2_hunter_patch.sp` → `l4d2_hunter_patch.smx` |
| **当前版本** | `0.2` |
| **作者 / 来源** | fdxx · AnneHappy 职责去重精简版（空爆伤害补丁统一收归 [`ANNE-FIX-02`](../ai_damage_fix/README.md)） |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `sourcescramble` |
| **配套 GameData** | [`gamedata/l4d2_hunter_patch.txt`](../../../gamedata/l4d2_hunter_patch.txt)（含 Linux & Windows 双端补丁） |
| **配置文件** | 自动生成 `cfg/sourcemod/l4d2_hunter_patch.cfg` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与双端 `gamedata/l4d2_hunter_patch.txt`，解压至 `left4dead2/`） | [`ANNE-FIX-22-hunter_patch.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-22-hunter_patch.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_hunter_patch.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/hunter_patch/l4d2_hunter_patch.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d2_hunter_patch.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/hunter_patch/l4d2_hunter_patch.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名补丁文件（放入 `addons/sourcemod/gamedata/`） | [`l4d2_hunter_patch.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_hunter_patch.txt) |

## 核心功能与 Anne 增强说明

1. **三项 0-CPU 原地指令修补（每项均支持 `0=原版默认 / 1=强制始终启用 / 2=强制始终禁用`）**：
   - **普通跳跃转飞扑（`convert_leap`）**：控制 Hunter 普通空格起跳后在空中撞上生还者是否转化为扑倒控制。
   - **平地起扑是否必须按蹲（`crouch_pounce`）**：设为 `2`（never）时允许 Hunter 在地面无需蓄力蹲下即可直接飞扑。
   - **远距离高扑加成伤害（`bonus_damage`）**：允许在战役模式强制开启对抗高扑扣血，或在特殊训练模式强制关闭高扑伤害。
2. **修复 `CTerrorPlayer::OnPouncedOnSurvivor` 空指针崩服**：
   - 在 `HasPlayerControlledZombies()` 模式下若无任何监听者订阅 `lunge_pounce` 事件（例如空服 Bot 互打阶段），引擎 `gameeventmanager->CreateEvent("lunge_pounce")` 返回 `NULL`，紧接着无判空直接调用 `event->SetInt("damage", dmg)` 引发服务器崩溃。本插件常驻订阅 `HookEvent("lunge_pounce")` 确保引擎始终获得合法事件对象。
3. **Anne 架构去重**：
   - 移除了与 [`ANNE-FIX-02` `l4d2_ai_damagefix` (`2.0.0`)](../ai_damage_fix/README.md) 重叠的空爆打断补丁，保证两插件同时加载时内存补丁地址互不踩踏。

## 安装方法

1. 确保服务器已安装 `SourceScramble` 扩展。
2. 下载 [`ANNE-FIX-22-hunter_patch.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-22-hunter_patch.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d2_hunter_patch`，按需修改 `cfg/sourcemod/l4d2_hunter_patch.cfg`。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d2_hunter_patch_convert_leap` | `0` | 是否将 Hunter 普通跳跃转化为飞扑（`0`=原版默认，`1`=始终转化，`2`=始终不转化） |
| `l4d2_hunter_patch_crouch_pounce` | `0` | 地面飞扑是否必须按住蹲键（`0`=原版默认，`1`=始终需要按蹲，`2`=免蹲即可直扑） |
| `l4d2_hunter_patch_bonus_damage` | `0` | 是否启用飞扑距离额外伤害（`0`=原版默认，`1`=始终开启高扑伤，`2`=始终禁用高扑伤） |
| `l4d2_hunter_patch_version` | `0.2` | 只读版本号标识 |
| `sm_hunter_patch_print_cvars` | `ADMFLAG_ROOT` (`z`) | 在控制台打印当前三项 Hunter 补丁的生效数值 |
