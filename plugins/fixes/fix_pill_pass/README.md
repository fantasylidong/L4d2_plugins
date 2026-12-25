# [ANNE-FIX-04] 药丸与肾上腺素传递判定修复 (`fix_pill_pass`)

> 一句话定位：通过 `SourceScramble` 内存补丁解除“交战状态下无法向队友递药”的原版限制，利用 `DHooks` 拦截多人同时向同一队友递药导致的药品掉地丢失 Bug，并支持手持药丸/肾上腺素按 `R` 键快捷递药。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-04` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/fix_pill_pass`） |
| **插件文件名** | `fix_pill_pass.sp` → `fix_pill_pass.smx` |
| **当前版本** | `1.2` |
| **作者 / 来源** | Alan, A1m`, Forgetest, Sir · AnneHappy 热路径优化版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks`、`sourcescramble` |
| **配套 GameData** | [`gamedata/fix_pill_pass.txt`](../../../gamedata/fix_pill_pass.txt)（含 Linux & Windows 双端签名与补丁） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata/fix_pill_pass.txt`，解压覆盖至 `left4dead2/`） | [`ANNE-FIX-04-fix_pill_pass.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-04-fix_pill_pass.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`fix_pill_pass.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/fix_pill_pass/fix_pill_pass.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`fix_pill_pass.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/fix_pill_pass/fix_pill_pass.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名文件（放入 `addons/sourcemod/gamedata/`） | [`fix_pill_pass.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/fix_pill_pass.txt) |

## 核心功能与 Anne 增强说明

1. **解除“交战中（In Combat）”禁递药限制**：
   - 原版 L4D2 在目标生还者处于尸潮围攻或交战判定中时，按右键递药会失效甚至卡手。本插件使用 `SourceScramble` 启用 `IsInCombatPillPass` 内存补丁，彻底移除该阻碍竞技与多特配合的底层限制。
2. **并发递药防掉地吞药保护（0.5s 飞行窗口回弹）**：
   - 当两名队友在 `0.5` 秒飞行窗口内同时向同一名空槽队友递药时，原版第二瓶药因目标槽位即将被占而直接坠落地面甚至穿模丢失。本插件通过 `DHooks` 挂载 `CBaseBeltItem::SecondaryAttack` Post 钩子，检测到目标已有在途递药时立即调用 `EquipPlayerWeapon` 将第二瓶药无损退回递药者手中。
3. **手持药品按 `R` 键（装填键）递药 & Anne 稀疏状态缓存**：
   - 开启 `fix_pill_pass_reload` 后，手持止痛药或肾上腺素按 `R` 键即可触发与右键一致的递药路径（避免右键推人与递药冲突）。
   - **Anne 热路径优化**：通过 `SDKHook_WeaponSwitchPost` 预先缓存真人玩家当前是否手持腰带药品（`g_bHoldingBeltItem[client]`），使 `OnPlayerRunCmd` 在未持药或未按 `R` 键时仅需两次布尔位判断即刻返回，消除每帧取武器类名的高频字符串开销。

## 安装方法

1. 确保服务器已安装 `DHooks`（SourceMod 1.12 自带）与 `SourceScramble` 扩展。
2. **推荐完整包安装**：下载 [`ANNE-FIX-04-fix_pill_pass.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-04-fix_pill_pass.zip)，解压覆盖至 `left4dead2/` 目录。
3. **手动单文件安装**：将 `fix_pill_pass.smx` 放入 `addons/sourcemod/plugins/`，将 `fix_pill_pass.txt` 放入 `addons/sourcemod/gamedata/`。
4. 重启服务器或执行 `sm plugins load fix_pill_pass`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 范围 | 说明 |
| --- | --- | --- | --- |
| `fix_pill_pass_reload` | `1` | `0 / 1` | 是否允许手持药丸或肾上腺素时按 `R`（装填键 `IN_RELOAD`）执行递药（`1`=开启，`0`=仅原版右键递药） |
