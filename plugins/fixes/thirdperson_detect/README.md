# [ANNE-FIX-10] 客户端第三人称视角状态检测库 (`thirdperson_detect`)

> 一句话定位：以 1 秒周期轮询存活生还者客户端 `c_thirdpersonshoulder` 变量并通过全局 Forward `TP_OnThirdPersonChanged` 广播给其他插件（如头顶麦标、腿部模型、武器特效插件）；Anne `1.5.4` 版新增 `versus` 基底模式真实视角检测支持。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-10` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/thirdperson_detect`） |
| **插件文件名** | `ThirdPersonShoulder_Detect.sp` → `ThirdPersonShoulder_Detect.smx` |
| **当前版本** | `1.5.4` |
| **作者 / 来源** | MasterMind420 & Lux · AnneHappy 对抗基底兼容增强版 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | SourceMod 内置 `sdktools` |
| **对外接口** | 注册库 `ThirdPersonShoulder_Detect` · 公共头文件 [`include/ThirdPersonShoulder_Detect.inc`](../../../include/ThirdPersonShoulder_Detect.inc) |
| **配套联动** | [`ANNE-FIX-09` 药役第三人称视角解锁修复 (`anne_thirdperson_fix`)](../anne_thirdperson_fix/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `ThirdPersonShoulder_Detect.inc`，解压至 `left4dead2/`） | [`ANNE-FIX-10-thirdperson_detect.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-10-thirdperson_detect.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`ThirdPersonShoulder_Detect.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/thirdperson_detect/ThirdPersonShoulder_Detect.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`ThirdPersonShoulder_Detect.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/thirdperson_detect/ThirdPersonShoulder_Detect.sp) |
| **公共头文件 (`.inc` Raw)** | 供依赖插件 `#include <ThirdPersonShoulder_Detect>` 编译使用 | [`ThirdPersonShoulder_Detect.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/ThirdPersonShoulder_Detect.inc) |

## 核心功能与 Anne 增强说明

1. **准确的第三人称状态机与死亡假状态修正**：
   - 原版 L4D2 客户端在开启第三人称时若角色阵亡、进救援柜复活或切换队伍，虽然客户端 `c_thirdpersonshoulder` 仍保持非 `0`，但实际相机已被引擎强制拉回第一人称/观察视角。本插件监听 `player_death`、`survivor_rescued`、`player_team` 自动置位修正标记，避免下游插件误判。
2. **Anne `1.5.4` 关键增强（`thirdpersonshoulder_detect_allow_versus`）**：
   - 上游原版只要检测到 `mp_gamemode == "versus"` 就无条件停止查询并向全插件强推“第一人称”。
   - Anne 版新增 `thirdpersonshoulder_detect_allow_versus` 开关：在配合 [`ANNE-FIX-09` (`anne_thirdperson_fix`)](../anne_thirdperson_fix/README.md) 解锁了药役 `!tp` 的服务器上将其设为 `1`，即可在 `versus` 基底配置中继续真实检测每名生还者的第三人称状态！

## 安装方法

1. 下载 [`ANNE-FIX-10-thirdperson_detect.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-10-thirdperson_detect.zip) 解压覆盖至 `left4dead2/` 目录。
2. 重启服务器或执行 `sm plugins load ThirdPersonShoulder_Detect`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 范围 | 说明 |
| --- | --- | --- | --- |
| `thirdpersonshoulder_detect_allow_versus` | `0` | `0 / 1` | `0` = 在 `versus` 模式下强制向所有下游插件报告第一人称（真人对抗默认）；`1` = 在 `versus` 基底模式（如药役）中正常查询并广播客户端真实的第三人称状态 |
| `ThirdPersonShoulder_Detect_Version` | `1.5.4` | 只读 | 插件版本号标识 |
