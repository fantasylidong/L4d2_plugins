# [ANNE-FIX-18] 三方图救援关 ForceFinaleStart 卡关软锁修复 (`force_finale_start_fix`)

> 一句话定位：修复大量三方地图通过机关/脚本向 `trigger_finale` 发送 `ForceFinaleStart` 输入启动救援时，因并非所有存活生还者都站在带有 `FINALE (64)` 属性的导航网格上而被引擎静默拒绝、导致救援关永久卡死（Softlock）的机制缺陷。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-18` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/force_finale_start_fix`） |
| **插件文件名** | `l4d_forcefinalestart_fix.sp` → `l4d_forcefinalestart_fix.smx` |
| **当前版本** | `1.0`（源码构建标签 `1.0-2026/10/24`） |
| **作者 / 来源** | Harry · AnneHappy 跨图 Nav 指针缓存防悬垂加固版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks`、`left4dhooks` |
| **配套 GameData** | 复用 [`gamedata/left4dhooks.l4d2.txt`](../../../gamedata/left4dhooks.l4d2.txt) 中的 `CBaseEntity::AcceptInput` 偏移 |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `left4dhooks.l4d2.txt`，解压覆盖至 `left4dead2/`） | [`ANNE-FIX-18-force_finale_start_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-18-force_finale_start_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d_forcefinalestart_fix.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/force_finale_start_fix/l4d_forcefinalestart_fix.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`l4d_forcefinalestart_fix.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/force_finale_start_fix/l4d_forcefinalestart_fix.sp) |
| **配套 GameData (`.txt` Raw)** | `left4dhooks` L4D2 签名偏移（`addons/sourcemod/gamedata/`） | [`left4dhooks.l4d2.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/left4dhooks.l4d2.txt) |

## 核心功能与 Anne 增强说明

1. **攻克三方图与多人生还者救援关启动软锁**：
   - Valve 在某次更新后为 `trigger_finale` 加入了反跑图校验：即便地图作者通过 `logic_relay` 发送强制启动指令 `ForceFinaleStart`，引擎仍要求**全场每一名生还者当前脚下的 Nav Area 都具有 `NAV_FINALE (64)` 标记**，否则直接拒绝开启救援尸潮！在 8 人多特服或设计紧凑的三方图机关房中，只要有 1 名玩家或 Bot 站在边缘未标 `FINALE` 的格子上，整张救援关就会彻底卡死无法推进。
   - 本插件通过 `DHooks` 拦截 `trigger_finale` 的 `CBaseEntity::AcceptInput`：在收到 `ForceFinaleStart` 的 `Pre` 阶段临时为全图缺失 `NAV_FINALE` 的导航区补上该标志位，并在 `Post` 阶段（外加下一帧安全兜底回调）**原样精确还原所有导航区的原始属性**，既保证救援 100% 正常触发，又绝不污染后续刷特与终局边界判定！
2. **Anne 跨图内存安全加固**：
   - 引入地图代数计数器 `g_iMapGen`，并在 `OnMapStart` / `OnMapEnd` 底层释放旧地图 Nav Mesh 内存前主动清空缓存的裸 `CNavArea*` 指针列表，防止换图临界帧异步回调写坏野指针导致崩服。

## 安装方法

1. 确保服务器已安装 `DHooks` 与 `left4dhooks`（含最新 `left4dhooks.l4d2.txt`）。
2. 下载 [`ANNE-FIX-18-force_finale_start_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-18-force_finale_start_fix.zip) 解压覆盖至 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load l4d_forcefinalestart_fix`。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 范围 | 说明 |
| --- | --- | --- | --- |
| `l4d_forcefinalestart_fix_enable` | `1` | `0 / 1` | 是否启用终局 `ForceFinaleStart` 防卡关修复（`1`=开启，`0`=关闭） |
| `l4d_forcefinalestart_fix_version` | `1.0-2026/10/24` | 只读 | 插件版本号标识 |
