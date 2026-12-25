# [ANNE-AI-20] HardSI 2.0 Tank 增强（连跳 / 投石 / 战术消耗驻留） (`ai_tank_2`)

> **定位**：无需 C++ actions 扩展的第二代全功能 Tank AI：支持连跳追击、防绕树、高抛投石预判，并内置与刷特器联动的战术消耗驻留压制系统。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-AI-20` |
| **所属分类** | 特感 AI 与导演刷特（`plugins/ai-spawn/ai_tank_2`） |
| **当前版本** | `2.0` |
| **作者 / 来源** | 夜羽真白, 东 (fantasylidong) · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选加速 / 协同** | 无 |
| **关联模块** | `ANNE-AI-01` · `ANNE-AI-03` · `ANNE-AI-19` · `ANNE-AI-21` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好插件及配套 GameData/翻译/配置，直接解压覆盖至 `left4dead2/`） | [`ANNE-AI-20-ai_tank_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-20-ai_tank_2.zip) |
| **预编译二进制 (`ai_tank_2.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`ai_tank_2.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_tank_2/ai_tank_2.smx) |
| **插件源码 (`ai_tank_2.sp`)** | 代码审阅或二次开发 | [`ai_tank_2.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/ai-spawn/ai_tank_2/ai_tank_2.sp) |
| **配套翻译文件 (`ai_tank_2.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（完整多语种见 `.zip` 包） | [`ai_tank_2.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/ai_tank_2.phrases.txt) |
| **公共头文件 (`infected_control.inc`)** | 供其他插件编译期调用 Native / Forward | [`infected_control.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/infected_control.inc) |
| **公共头文件 (`treeutil.inc`)** | 供其他插件编译期调用 Native / Forward | [`treeutil.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/treeutil.inc) |
| **公共头文件 (`vector_show.inc`)** | 供其他插件编译期调用 Native / Forward | [`vector_show.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/vector_show.inc) |

## 核心功能与模块化选型说明

> **体系选型指引**：属于 **HardSI 2.0 / Classic 纯 SourcePawn 轻量特感 AI 系列**：**零自定义 C++ `actions`/`anne_nextbot` 扩展依赖**，仅需 `left4dhooks` 即可在任何 Linux / Windows 服运行（**同一兵种切勿与 `ANNE-AI-03..09` 3.0 系列同时加载**）。

- **纯 SourcePawn 完整战术消耗系统**：当生还者火力过猛或处于开阔劣势地形时，AI Tank 可自动切入掩体消耗态等待特感波次协同进攻（可通过 ConVar 一键关闭消耗仅保留纯追击连跳）。
- **三款 Tank AI 选型对照**：追求最强打铁/躲火反射且装有 `actions_anne` 扩展选 [`ANNE-AI-03 ai_tank3`](../ai_tank3/README.md)；不装 `actions` 扩展但需要战术消耗选本插件 `ANNE-AI-20`；需要最纯粹轻量的基础连跳投石 Tank 选 [`ANNE-AI-21 ai_tank_classic`](../ai_tank_classic/README.md)。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-AI-20-ai_tank_2.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-AI-20-ai_tank_2.zip)，解压直接覆盖至服务端 `left4dead2/` 目录（自动就位 `plugins/`、`gamedata/`、`translations/` 等全部关联文件）。
2. **单文件手动安装**：将 `ai_tank_2.smx` 放入 `left4dead2/addons/sourcemod/plugins/`，并按上方下载表同步放入配套的 `gamedata` / `translations` / 配置文件。
3. **加载生效**：重启服务端或通过控制台执行 `sm plugins load ai_tank_2`。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（提取自源码） |
| --- | --- | --- |
| `sm_checkladder` | *(管理员命令)* | 测试当前地图有多少个梯子 |
| `ai_Tank_Bhop` | `"1"` | 是否开启坦克连跳 |
| `ai_TankBhopSpeed` | `"60"` | 坦克连跳速度 |
| `ai_Tank_StopDistance` | `"135"` | Tank在距离目标多远位置停下连跳 |
| `ai_TankConsume` | `"0"` | 是否开启坦克消耗 |
| `ai_TankSneakTime` | `"0"` | tank会消耗到下一波生成时间小于ai_TankSneakTime,0为关闭，消耗开启的时候不启用 |
| `ai_TankConsumeInfSub` | `"1"` | 当前特感少于等于特感上限减去这个值的时，坦克可以消耗 |
| `ai_TankConsumeRayRaidus` | `"1500"` | 射线找消耗位的范围，从坦克当前位置开始计算 |
| `ai_TankConsumeDistance` | `"1200"` | 射线找到的消耗位需要离生还者这么远 |
| `ai_TankFindNewConsumePosDistance` | `"750"` | 最近的生还者离坦克这么远坦克会重新找消耗位 |
| `ai_TankForceAttackDist` | `"350"` | 生还者距离坦克这么近坦克会强制攻击 |
| `ai_TankForceAttackProgress` | `"10"` | 开始消耗时记录生还者路程，当超过路程加这个值时不允许消耗 |
| `ai_TankConsumePosRaidus` | `"100"` | 坦克走出了消耗位中心坐标以这个值为半径画圆的范围，会强制重新进入 |
| `ai_TankConsumeHealth` | `"2000"` | 坦克血量少于这个值时强制压制 |
| `ai_TankVomitAttackNum` | `"1"` | 有这个值的生还者在坦克消耗时被喷，坦克会强制压制 |
| `ai_TankConsumeIncapNum` | `"1"` | 坦克强制压制时，如果令这个数量的生还者倒地，如果可以消耗则继续消耗 |
| `ai_TankAirAngleRestrict` | `"57"` | 坦克当前速度与到目标的向量大于这个角度将会停止连跳 |
| `ai_TankConsumeRockInterval` | `"4"` | 坦克在消耗位上时多少秒扔一次石头 |
| `ai_TankTarget` | `"0"` | 坦克目标选择：0=自然目标选择，1=最近，2=血量最低，3=血量最高 |
| `ai_TankTreeDetect` | `"1"` | 是否开启防止绕树功能 |
| `ai_TankAntiTreeMethod` | `"1"` | 防止绕树的方法：1=选择新的目标，2=传送到绕树生还位置 |
| `ai_TankThow` | `"1"` | 是否允许坦克丢石头 |
| `ai_TankThrowRange` | `"250,500"` | 允许坦克丢石头的范围，中间用逗号隔开，不能有空格 |
