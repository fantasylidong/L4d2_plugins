# [ANNE-AI-21] HardSI Classic 经典纯追击连跳 Tank AI (`ai_tank_classic`)

> **定位**：纯 left4dhooks 驱动的经典款高侵略性 Tank AI：专注直压连跳、视角加速挥拳与预判投石，不含复杂消耗驻留，适合快节奏战役与多特爽服。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-21` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_tank_classic`） |
| **当前版本** | `1.0` |
| **作者 / 来源** | Breezy, High Cookie, Harry, Sorallll, PaimonQwQ, 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-03` · `ANNE-AI-19` · `ANNE-AI-20` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-21-ai_tank_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-21-ai_tank_classic.zip) |
| **预编译二进制 (`ai_tank_new.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_tank_new.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_tank_classic/ai_tank_new.smx) |
| **插件源码 (`ai_tank_new.sp`)** | 代码审阅或二次开发 | [`ai_tank_new.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_tank_classic/ai_tank_new.sp) |
| **配套翻译文件 (`ai_tank_new.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`ai_tank_new.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/ai_tank_new.phrases.txt) |
| **公共头文件 (`treeutil.inc`)** | 供其他插件编译期调用 Native / Forward | [`treeutil.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/treeutil.inc) |
| **公共头文件 (`vector_show.inc`)** | 供其他插件编译期调用 Native / Forward | [`vector_show.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/vector_show.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **零自定义扩展、零驻留拖局**：纯粹正面压迫风格，出克即刻高速连跳逼团，无 GameData 额外签名负担，兼容所有 Windows / Linux 战役与多特服务器。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-21-ai_tank_classic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-21-ai_tank_classic.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_tank_new.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_tank_new`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_con` | *(管理员命令)* | 插件注册指令 |
| `ai_Tank_BhopSpeed` | `"60.0"` | Tank连跳的速度 |
| `ai_Tank_StopDistance` | `"130"` | Tank在距离目标多远位置停下来 |
| `ai_Tank_Bhop` | `"1"` | 是否开启Tank连跳功能：0=关闭，1=开启 |
| `ai_Tank_Throw` | `"1"` | 是否允许Tank投掷石块：0=关闭，1=开启 |
| `ai_TankThrowDistance` | `"450"` | Tank距离目标多近允许投掷石块 |
| `ai_TankBlockThrowDistance` | `"200"` | Tank距离目标多近时阻止投掷石块 |
| `ai_TankTarget` | `"1"` | Tank目标选择：1=最近，2=血量最少，3=血量最多 |
| `ai_TankTreeDetect` | `"1"` | 生还者与Tank进行秦王绕柱时进行的操作：0=关闭此项，1=切换目标，2=将Tank传送至绕树的生还者后 |
| `ai_TankTreeNewTargetDistance` | `"300"` | Tank记录绕树生还者并选择新目标后，距离新目标多近重置绕树目标记录 |
| `ai_TankAirAngles` | `"60.0"` | Tank在空中的速度向量与到生还者的方向向量夹角大于这个值停止连跳 |
| `ai_TankConsume` | `"0"` | 是否开启Tank消耗功能 |
| `ai_TankConsumeHeight` | `"100"` | Tank进行消耗时将会优先选择高于这个高度的位置，如无则随机选位 |
| `ai_TankConsumeLimit` | `"0"` | 感染者团队少于等于当前刷特数量 - 这个值的特感时 |
| `ai_TankConsumeRaidus` | `"80.0"` | Tank消耗位置的范围，从中心坐标以这个半径画圆 |
| `ai_TankAttackVomitedNum` | `"1"` | 如果有这个数量的生还者被Boomer喷吐到，正在进行消耗的Tank将会攻击 |
| `ai_TankVomitCanInstantAttack` | `"1"` | 是否开启固定数量生还者被喷吐后Tank立刻攻击 |
| `ai_TankVomitAttackInterval` | `"20.0"` | 从开始被喷且Tank允许攻击时开始，这个时间内Tank允许攻击 |
| `ai_TankTeleportForwardPercent` | `"10"` | Tank开始消耗时，记录此时生还者行进距离x，生还者前压超过x + 这个值时，Tank会传送至生还者处进行压制 |
| `ai_TankConsumeLimitNum` | `"5"` | Tank最多进行消耗的次数（找到一次消耗位并抵达消耗位算 1 次消耗） |
| `ai_TankConsumeType` | `"6"` | Tank进行消耗将会按照哪种特感类型找位：1=Smoker，2=Boomer，3=Hunter，4=Spitter，5=Jockey，6=Charger，8=Tank |
| `ai_TankRetreatAirAngles` | `"75.0"` | Tank在回避的连跳过程中视角与速度超过这个值将会停止连跳 |
| `ai_TankConsumeAction` | `"2"` | Tank在消耗范围内将会：1=冰冻，2=可活动但不允许超出消耗范围 |
| `ai_TankConsumeDamagePercent` | `"50"` | Tank在消耗过程中只会受到这个百分比的伤害 |
| `ai_TankForceAttackDistance` | `"300"` | Tank在离最近生还这个距离时即使可以消耗也不会当着生还的面回避生还（强制压制） |
| `ai_TankIncappedCount` | `"1"` | 强制压制时，需要拍倒这个数量的生还者才允许继续检测是否可以消耗 |
| `ai_TankConsumeHealthLimit` | `"1200"` | Tank在少于这么多血量时不会消耗 |
| `ai_TankConsumeValidRaidus` | `"1800"` | Tank在当前消耗位上，如果当前消耗位不能直视生还，则以这个半径重新找位 |
| `ai_TankConsumeDistance` | `"1200"` | Tank消耗找位的位置必须离生还者大于这个距离 |
