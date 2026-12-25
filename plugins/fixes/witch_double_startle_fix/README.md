# [ANNE-FIX-17] 游荡 Witch 双重惊吓硬直修复 (`witch_double_startle_fix`)

> 一句话定位：修复原版 L4D2 游荡女巫（Wandering Witch）在被惊扰暴起时重复播放两次惊吓抬头动作（`m_nSequence == 30`），导致原地卡顿硬直白白挨打的原版动作状态机 Bug。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-17` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/witch_double_startle_fix`） |
| **插件文件名** | `Witch_Double_Startle_Fix.sp` → `Witch_Double_Startle_Fix.smx` |
| **当前版本** | `1.2` |
| **作者 / 来源** | Lux · AnneHappy 生命周期与重开边界加固版 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | SourceMod 内置 `sdktools`、`sdkhooks`（零外部扩展与零 GameData 依赖） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录） | [`ANNE-FIX-17-witch_double_startle_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-17-witch_double_startle_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`Witch_Double_Startle_Fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/witch_double_startle_fix/Witch_Double_Startle_Fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`Witch_Double_Startle_Fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/witch_double_startle_fix/Witch_Double_Startle_Fix.sp) |

## 核心功能与 Anne 增强说明

1. **修复白天/游荡 Witch 二次惊吓罚站 Bug**：
   - 在白天的战役章节或启用游荡女巫的对局中，游荡状态的 Witch 被枪击或近身惊扰进入暴走追击状态时，原版动画控制经常错误重入序列 `30`（惊吓硬直动画），使女巫在原地停顿两次毫无威胁。
   - 本插件在存活 `witch` 实体的 `SDKHook_Think` 中检测当 `m_nSequence == 30` 时立即将动画周期 `m_flCycle` 推进至 `1.0`，干净终结多余的二次惊吓硬直，使其像坐姿女巫一样果断发起追击。
2. **Anne `1.2` 边界安全加固**：
   - 补齐热加载（Late-load）与 `round_start` 回合重开已有女巫扫描、女巫死亡（`witch_killed` / `m_iHealth < 1`）与实体销毁（`OnEntityDestroyed`）即时摘钩，以及 `OnMapEnd` / `OnPluginEnd` 全表清理，杜绝悬垂索引或重复 `SDKHook` 叠加。

## 安装方法

1. 下载 [`ANNE-FIX-17-witch_double_startle_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-17-witch_double_startle_fix.zip) 解压覆盖至 `left4dead2/` 目录（或直接将 `Witch_Double_Startle_Fix.smx` 放入 `addons/sourcemod/plugins/`）。
2. 重启服务器或执行 `sm plugins load Witch_Double_Startle_Fix`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `witch_double_start_fix` | `1.2` | 只读版本号标识（加载即自动对场上游荡 Witch 生效，无需额外配置） |
