# [ANNE-GP-46] 开局安全屋随机或自定义近战武器刷新器 (`melee_in_saferoom`)

> 一句话定位：每回合开局在起始安全屋内自动生成指定数量的随机近战武器或按种类精确配比的自定义近战清单，内置重试与默认近战池回退保障不空刷。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-46` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/melee_in_saferoom`） |
| **当前版本** | `2.0.7` |
| **作者 / 来源** | N3wton, AnneHappy (东) · 安全屋延迟重试防丢近战增强版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外扩展依赖（纯 SourceMod 官方标准库 `sourcemod` + `sdktools`） |
| **可选联动** | [`ANNE-GP-47` (`allow_cs_weapons`)](../allow_cs_weapons/README.md) · 近战解锁脚本或武器限制插件 |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（零外部依赖，直接解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-46-melee_in_saferoom.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-46-melee_in_saferoom.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`MeleeInTheSafeRoom.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/melee_in_saferoom/MeleeInTheSafeRoom.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`MeleeInTheSafeRoom.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/melee_in_saferoom/MeleeInTheSafeRoom.sp) |

## 核心功能与解耦架构说明

- **两种安全屋近战投放模式**：
  - **随机抽取模式 (`l4d2_MITSR_Random 1`)**：根据当前战役地图的 `MeleeWeapons` 字符串表自动收集所有合法可用近战类型，在安全屋出生点/医疗包附近随机刷出 `l4d2_MITSR_Amount` 把近战武器；对抗模式上下半场自动复用同一组随机序列，保证双方拿到的近战组合绝对公平一致！
  - **固定清单模式 (`l4d2_MITSR_Random 0`)**：按棒球棍、板球拍、撬棍、电吉他、消防斧、平底锅、高尔夫球杆、小刀、武士刀、砍刀、防暴盾牌、警棍各自的独立 ConVar 数量精确刷出。
- **Anne 防空刷可靠性加固**：针对部分地图首帧尚未刷出生还者或 `MeleeWeapons` 字符串表尚未填充导致的偶发不刷近战问题，增加了 `MELEE_SPAWN_MAX_ATTEMPTS`（最多 12 次定时重试）、`player_spawn` 触发补偿及 13 种官方近战默认池兜底预缓存，彻底解决开局安全屋漏刷近战的问题。

## 安装方法

1. **推荐完整包安装**：下载 [`ANNE-GP-46-melee_in_saferoom.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-46-melee_in_saferoom.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **手动单文件安装**：将 `MeleeInTheSafeRoom.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
3. 首次加载会自动生成 `cfg/sourcemod/MeleeInTheSafeRoom.cfg`，修改参数后重启或换图生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 权限 | 说明 |
| --- | --- | --- |
| `l4d2_MITSR_Enabled` | `"1"` | 是否开启开局安全屋自动刷近战武器（`1` = 开启，`0` = 关闭） |
| `l4d2_MITSR_Random` | `"1"` | 刷出模式（`1` = 从当前地图可用池随机刷出，`0` = 按下方各武器独立数量刷出） |
| `l4d2_MITSR_Amount` | `"8"` | 当 `l4d2_MITSR_Random = 1` 时，在安全屋内随机刷出的近战总把数 |
| `l4d2_MITSR_BaseballBat` / `CricketBat` / `Crowbar` | `"1"` / `"1"` / `"1"` | `Random = 0` 时刷出的棒球棍、板球拍、撬棍数量 |
| `l4d2_MITSR_ElecGuitar` / `FireAxe` / `FryingPan` | `"1"` / `"1"` / `"1"` | `Random = 0` 时刷出的电吉他、消防斧、平底锅数量 |
| `l4d2_MITSR_GolfClub` / `Knife` / `Katana` / `Machete` | `"1"` / `"1"` / `"1"` / `"1"` | `Random = 0` 时刷出的高尔夫球杆、小刀、武士刀、砍刀数量 |
| `l4d2_MITSR_RiotShield` / `Tonfa` | `"1"` / `"1"` | `Random = 0` 时刷出的防暴盾牌、警棍数量 |
| `l4d2_MITSR_Version` | `"2.0.7"` | 插件当前版本号只读标识 |
| `sm_melee` | `ADMFLAG_KICK` (`c`) | 在控制台列出当前战役地图字符串表中允许刷出的全部近战武器类名 |
