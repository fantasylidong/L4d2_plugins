# [ANNE-SRV-12] Anne 团灭快速结算、过关补给与黑白提醒 (`anne_round_wipe_reset`)

> **定位**：从 server.sp / duoteserver.sp 拆出的生还者全队控死/倒地快速团灭判定、硬核 coopmode、过关回血/满状态重置、安全屋自动发药与黑白提醒模块。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-12` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_round_wipe_reset`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | def075, Caibiii, 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选协同模块** | `ANNE-SRV-11`、`ANNE-SRV-13`、`ANNE-SRV-14` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-12-anne_round_wipe_reset.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-12-anne_round_wipe_reset.zip) |
| **预编译二进制 (`anne_round_wipe_reset.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_round_wipe_reset.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_round_wipe_reset/anne_round_wipe_reset.smx) |
| **插件源码 (`anne_round_wipe_reset.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_round_wipe_reset.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_round_wipe_reset/anne_round_wipe_reset.sp) |
| **多语言翻译 (`server.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`server.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/server.phrases.txt) |

## 核心功能与解耦设计说明

- **消除全队被控后的漫长垃圾等待**：当所有存活生还者均处于倒地、挂边或被特感死控且无自救可能时，按可调延迟快速触发团灭重开，大幅提升多特战役节奏。
- **灵活的过关状态策略**：支持配置章节过渡后“不满 50 血自动补至 50 血”或“全满血重置状态”，可选新回合安全屋自动补充药丸与复活本关阵亡队友，以及生还者第三次倒地（黑白状态）全队醒目预警与烟花噪音过滤。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-12-anne_round_wipe_reset.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-12-anne_round_wipe_reset.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_round_wipe_reset.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_round_wipe_reset`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `anne_fast_wipe_enable` | ConVar（默认 `"1"`） | 全队生还者均倒地/失能时是否立即快速处死结算 (0/1) |
| `coopmode` | ConVar（默认 `"0"`） | 硬核单人模式：生还者倒地是否直接死亡 (0=关闭, 1=开启) |
| `anne_reset_on_transition` | ConVar（默认 `"0"`） | 通关/切图时是否回满实血并重置全队背包为单手枪 (0/1) |
| `anne_heal50_on_transition` | ConVar（默认 `"0"`） | 通关/切图时是否将不足 50 实血的存活生还者补至 50 并清零倒地次数（仅在 anne_reset_on_transition=0 时生效） |
| `anne_autogive_on_leave_safe_area` | ConVar（默认 `"1"`） | 首次离开安全区时是否自动复活死亡生还、补发药丸并为 Bot 配发冲锋枪 (0/1) |
| `anne_heal_on_leave_safe_area` | ConVar（默认 `"1"`） | 首次离开安全区补给时是否回满实血并重置倒地次数 (0/1) |
| `anne_spawn_warp_to_start` | ConVar（默认 `"1"`） | 非首章生还者生成后是否在出安全门前自动传送回起始安全屋 (0/1) |
| `anne_round_wipe_count` | ConVar（默认 `"0"`） | 当前地图已发生的团灭次数（只读状态） |
| `l4d_bw_notify_enable` | ConVar（默认 `"1"`） | 是否启用生还者第三次倒地救起黑白提醒 (0/1) |
| `l4d_bw_notify_team` | ConVar（默认 `"1"`） | 黑白提醒范围：0=仅提醒本人, 1=全队广播 |
| `l4d_bw_notify_sound` | ConVar（默认 `"ui/beep07.wav"`） | 生还者进入黑白状态时播放的提示音效（留空不播放） |
| `anne_block_fireworks_sound` | ConVar（默认 `"1"`） | 非战役写实模式下是否屏蔽烟花爆炸噪音防盖住特感音效 (0/1) |
