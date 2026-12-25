# [ANNE-FUN-06] 一代风格第一人称低头可见双腿 (`survivor_legs`)

> **一句话定位**：在 Left 4 Dead 2 中还原《求生之路 1》经典的沉浸式第一人称低头可见角色双腿与下半身动作效果，零配置即插即用。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-06` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/survivor_legs`） |
| **当前版本** | `1.5.2` |
| **作者 / 来源** | Lux · Anne 多语言整理版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **外部依赖** | 无额外扩展依赖（仅使用官方内置 `sdktools` / `sdkhooks`） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + 多语种 `Survivor_Legs.phrases.txt`，解压至 `left4dead2/` 即可） | [`ANNE-FUN-06-survivor_legs.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-06-survivor_legs.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`Survivor_Legs.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/survivor_legs/Survivor_Legs.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`Survivor_Legs.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/survivor_legs/Survivor_Legs.sp) |

---

## 三、核心功能说明

- **真实匹配当前生还者外观**：自动识别玩家当前操控的一代/二代 8 名生还者模型（含中途换人插件切换角色后的模型同步），在第一人称低头、跳跃、蹲伏、爬梯时展示对应的双腿与鞋裤动作。
- **零穿模防干扰保护**：自动通过 `SDKHook_SetTransmit` 仅对玩家本人下发自身腿部实体（不向其他队友或旁观者广播冗余网络数据），并在倒地、挂边、被特感控制、切入第三人称或死亡时自动隐藏。
- **引擎角度锁定自动修正**：加载后自动锁定内部 `mp_facefronttime -1`，确保角色下半身骨骼朝向与准星移动方向自然贴合。

---

## 四、安装步骤

1. 下载 [`ANNE-FUN-06-survivor_legs.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-06-survivor_legs.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. 重启服务器或执行 `sm plugins load Survivor_Legs` 即可生效。

---

## 五、参数与指令（ConVars & Commands）

本插件为**零配置全自动**设计，无玩家命令；仅提供一个只读版本号标识参数：

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `survivor_legs_version` | `"1.5.2"` | 插件运行版本只读标识（已移除 `FCVAR_NOTIFY` 避免占用 `A2S_RULES` 字节配额） |
