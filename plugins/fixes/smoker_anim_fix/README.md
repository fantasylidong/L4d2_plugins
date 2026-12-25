# [ANNE-FIX-08] AI Smoker 吐舌起手动画对齐修复 (`smoker_anim_fix`)

> 一句话定位：修复原版 AI Smoker 发射舌头时缺少真人玩家专属起手动作、导致生还者无法通过视觉前摇预判切舌/推舌的问题；Anne `2.0` 版实现按需单客户端 `AnimHook` 动态挂载、抓人即刻放行与下一帧安全摘钩。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-08` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/smoker_anim_fix`） |
| **插件文件名** | `smoker_anim_fix.sp` → `smoker_anim_fix.smx` |
| **当前版本** | `2.0` |
| **作者 / 来源** | HoongDou · `morzlee` (`AnneHappy`) 热路径降耗与安全复位重构 |
| **编译平台** | **跨平台 (`Linux / Windows`)** · SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `left4dhooks`（含 `dhooks`） |
| **配置文件** | 自动生成 `cfg/sourcemod/l4d2_smoker_anim_fix.cfg` |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（解压覆盖至服务端 `left4dead2/` 目录） | [`ANNE-FIX-08-smoker_anim_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-08-smoker_anim_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`smoker_anim_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/smoker_anim_fix/smoker_anim_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`smoker_anim_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/smoker_anim_fix/smoker_anim_fix.sp) |

## 核心功能与 Anne 增强说明

1. **还原与真人一致的吐舌起手前摇**：
   - 原版 L4D2 中 AI Smoker 在移动或转身瞬间发射舌头（`ability_tongue`, `context == 1`）时，模型经常保持奔跑/站立序列而不播放吐舌动作，使高难度药役/多特服玩家难以通过动作反馈抓秒切时机。
   - 本插件在起手瞬间调用 `L4D2Direct_DoAnimationEvent(client, 4, 1)` 并在短时间窗口（默认 `0.6s`）内将动作序列覆盖为 `L4D2_ACT_TERROR_SMOKER_SENDING_OUT_TONGUE`。
2. **Anne `2.0` 核心性能与稳定性重构**：
   - **稀疏按需 `AnimHookEnable`**：不再对全场所有客户端常驻挂载动画钩子！仅在某个 AI Smoker 真正开始吐舌的 `0.6` 秒窗口期内对其单独启用 `AnimHookEnable`，窗口结束或抓到目标后立即调用 `AnimHookDisable`，使 `left4dhooks` 引用计数归零并自动关闭底层全局 `SelectWeightedSequence` Detour！
   - **抓人即止（`smoker_anim_fix_end_on_grab 1`）**：一旦触发 `tongue_grab`，立即解除起手动画覆盖，交还引擎正常播放拉人/拖拽动画，消除滑步违和感。
   - **下一帧安全摘钩与全边界复位**：避免在 `OnSmokerAnimPre` 回调栈内部自摘钩子引发迭代器风险，改由 `RequestFrame` 安全摘除，并完整覆盖死亡、重生、切队、人机互换、过关、团灭与换图复位。

## 安装方法

1. 确保服务器已安装 `left4dhooks`。
2. 下载 [`ANNE-FIX-08-smoker_anim_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-08-smoker_anim_fix.zip) 解压覆盖至 `left4dead2/` 目录（或将 `smoker_anim_fix.smx` 放入 `addons/sourcemod/plugins/`）。
3. 重启服务器或执行 `sm plugins load smoker_anim_fix`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 范围 | 说明 |
| --- | --- | --- | --- |
| `smoker_anim_fix_enabled` | `1` | `0 / 1` | 是否启用 AI Smoker 吐舌动画对齐修复 |
| `smoker_anim_fix_hold_window` | `0.6` | `0.0 ~ 2.0` (秒) | 吐舌起手后强制保持吐舌动作序列的窗口时长 |
| `smoker_anim_fix_safety_timer` | `2.0` | `0.5 ~ 5.0` (秒) | 极端未触发抓人/释放事件时的兜底状态复位定时器时长 |
| `smoker_anim_fix_end_on_grab` | `1` | `0 / 1` | 舌头成功抓住目标瞬间是否立即结束强制窗口并恢复原生拖拽动画（推荐 `1`） |
