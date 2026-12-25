# [ANNE-GP-18] 多人战役安全屋医疗包按人数动态发放 (`saferoom_medkit_dynamic`)

> 一句话定位：回合开始清理起点安全屋内固定医疗包，并在生还者离开安全区域时按当前实际生还者人数动态分发对应数量的医疗包。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-GP-18` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/saferoom_medkit_dynamic`） |
| **当前版本** | `2.1.0` |
| **作者 / 来源** | morzlee (AnneHappy) · Anne 原创多人战役补给平衡插件（支持 KeyValues 分人数档位配置） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选联动 / 配套模块** | [`ANNE-GP-19` 开局满血发包微插件](../give_item_start/README.md) · [`ANNE-GP-17` 动态枪械备弹](../dynamic_ammo/README.md) |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含标准目录层级、配套依赖文件与构建信息，解压覆盖至 `left4dead2/` 即可） | [`ANNE-GP-18-saferoom_medkit_dynamic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-18-saferoom_medkit_dynamic.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_med_dynamic.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/saferoom_medkit_dynamic/l4d2_med_dynamic.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅与二次开发 | [`l4d2_med_dynamic.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/saferoom_medkit_dynamic/l4d2_med_dynamic.sp) |
| **多语言翻译文件 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（完整多语种随 `.zip` 打包） | [`sr_medkit.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/sr_medkit.phrases.txt) |

## 核心功能与解耦设计说明

- **解决 5~16 人多人生还者服只有 4 个包的尴尬**：原版地图安全屋固定只刷 4 个急救包；本插件在开局扫描并移除安全屋原生急救包，待出门时刻按在场生还者总人数公平发包。
- **自动生成可定制阶梯配置**：首次运行自动在 `cfg/sourcemod/sr_medkit_refill_kv.cfg` 生成人数区间与发包数映射表，服主可精细调节不同人数下的补给强度（例如 4 人发 4 包、8 人发 6 包或全员 1 包）。

## 安装方法

1. **推荐方式（完整包覆盖）**：下载上方 [`ANNE-GP-18-saferoom_medkit_dynamic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-18-saferoom_medkit_dynamic.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/{plugins,gamedata,translations}` 排布）。
2. **单文件热更方式**：将 [`l4d2_med_dynamic.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/saferoom_medkit_dynamic/l4d2_med_dynamic.smx) 放入 `left4dead2/addons/sourcemod/plugins/`（若上方列有配套 `gamedata` 或 `translations`，请确保对应目录已存在该文件）。
3. 重启服务器或在服务端控制台执行 `sm plugins load l4d2_med_dynamic` 即可生效。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 | 默认值 / 类型 | 说明 |
| --- | --- | --- |
| `sr_medkit_enable` | `0` | 安全屋动态医疗包接管开关（`1`=开启，`0`=关闭） |
| `sr_medkit_scan_delay` | `1.5` | `round_start` 后延迟多少秒扫描清理安全屋内的原版固定急救包 |
| `sr_medkit_debug` | `0` | 是否输出安全屋扫包与出门发包详细调试日志 |
| `sm_srmedkit_apply` | `(管理员指令)` | 手动立即执行一次安全屋医疗包重扫与动态分发逻辑 |
