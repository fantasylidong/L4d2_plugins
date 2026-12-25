# [ANNE-FIX-21] 高 Tickrate 服务器 SG552 开镜 FOV 异常修复 (`sg552_tickrate_fix`)

> 一句话定位：修复在 60/100 Tick 高刷新率服务器上使用 SG-552 步枪开镜射击打空最后一发子弹、换弹、起跳或高处跌落时，客户端视野（FOV）缩放卡死、鬼畜抽搐的原版动画/网络预测缺陷；Anne `2.2` 版实现仅对持 SG-552 且开镜玩家稀疏执行并支持动态读取自定义弹匣容量。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-21` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/sg552_tickrate_fix`） |
| **插件文件名** | `lfd_both_fixSG552.sp` → `lfd_both_fixSG552.smx` |
| **当前版本** | `2.2` |
| **作者 / 来源** | bullet28 · AnneHappy 持枪稀疏缓存与动态弹匣兼容增强版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `sourcescramble` |
| **可选软联动** | `L4D2_GetIntWeaponAttribute`（如安装了 `l4d2_weapon_attributes`，自动适配修改后的 SG-552 弹匣上限） |
| **配套 GameData** | [`gamedata/lfd_both_fixSG552.txt`](../../../gamedata/lfd_both_fixSG552.txt)（含 Linux & Windows 双端偏移与补丁） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata/lfd_both_fixSG552.txt`，解压至 `left4dead2/`） | [`ANNE-FIX-21-sg552_tickrate_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-21-sg552_tickrate_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`lfd_both_fixSG552.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/sg552_tickrate_fix/lfd_both_fixSG552.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`lfd_both_fixSG552.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/sg552_tickrate_fix/lfd_both_fixSG552.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名偏移配置（放入 `addons/sourcemod/gamedata/`） | [`lfd_both_fixSG552.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/lfd_both_fixSG552.txt) |

## 核心功能与 Anne 增强说明

1. **彻底消除高 Tickrate 下 SG-552 开镜 FOV 抽搐**：
   - 原版 L4D2 针对 30 Tick 设计了 SG-552 的 `CTerrorGun::CycleZoom` 与 `m_flFOVTime` 状态切换；在 60/100 Tick 服务器上，开镜打完最后一发自动换弹、开镜按 `R` 换弹或开镜跳跃离地时，客户端与服务端 FOV 状态不同步导致镜头反复拉扯抖动。
   - 本插件结合瞬时单帧 `SourceScramble` `zoom` 内存补丁与 `CTerrorGun::CycleZoom` 虚函数调用，在上述临界动作发生时干净平滑地退出开镜状态。
2. **Anne `2.2` 热路径与武器平衡兼容优化**：
   - **持枪状态预缓存**：通过 `SDKHook_WeaponSwitchPost` 维护 `g_bHoldingSG552[client]`，未持有 SG-552 或未开镜的玩家在 `OnPlayerRunCmd` 中首行布尔判假立即退出，彻底消除 100 Tick 下对全场玩家每帧查询武器类名的冗余开销。
   - **动态弹匣上限适配**：通过可选 Native `L4D2_GetIntWeaponAttribute("weapon_rifle_sg552", L4D2IWA_CLIPSIZE)` 实时获取武器修改插件设定的真实满弹匣容量（未安装时默认回退原版 `50` 发），避免改装 55/60 发弹匣后满弹按 `R` 误关镜。

## 安装方法

1. 确保服务器已安装 `SourceScramble` 扩展。
2. 下载 [`ANNE-FIX-21-sg552_tickrate_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-21-sg552_tickrate_fix.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load lfd_both_fixSG552`。

## 核心参数与指令（ConVars & Commands）

> 本插件开箱即自动生效，**无额外 ConVar 或控制台指令**。
