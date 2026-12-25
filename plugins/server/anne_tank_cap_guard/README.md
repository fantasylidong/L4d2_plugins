# [ANNE-SRV-13] Anne 多克数量上限守卫与三方终章克规则 (`anne_tank_cap_guard`)

> **定位**：从 server.sp 拆出的克数上限守卫（!kicktank）与三方图救援关单波事件 Tank 防堆叠规则插件。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-13` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/anne_tank_cap_guard`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | def075, Caibiii, 东 (Decoupled) · 原创自研 (Anne / 东) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks (dhooks)` |
| **可选协同模块** | `witch_and_tankifier (ANNE-GP-37)`、`ANNE-SRV-11`、`ANNE-SRV-12`、`ANNE-GP-37` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-13-anne_tank_cap_guard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-13-anne_tank_cap_guard.zip) |
| **预编译二进制 (`anne_tank_cap_guard.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`anne_tank_cap_guard.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_tank_cap_guard/anne_tank_cap_guard.smx) |
| **插件源码 (`anne_tank_cap_guard.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`anne_tank_cap_guard.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/anne_tank_cap_guard/anne_tank_cap_guard.sp) |
| **多语言翻译 (`server.phrases.txt`)** | 放入 `addons/sourcemod/translations/`（含 `chi/` 等多语种目录完整打包于 `.zip`） | [`server.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/server.phrases.txt) |

## 核心功能与解耦设计说明

- **严防导演系统多刷失控 AI Tank**：实时监测场上存活 Tank 总数，一旦超过设定上限自动剔除多余 AI Tank，并支持管理员通过 `!kicktank` 手动清理异常克。
- **三方图终局防暴走适配**：针对部分第三方地图终局无限叠加双克/三克脚本的问题，支持开启三方图救援阶段单事件单 Tank 限制。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-13-anne_tank_cap_guard.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-13-anne_tank_cap_guard.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `anne_tank_cap_guard.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load anne_tank_cap_guard`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `l4d_multislots_autokicktank` | ConVar（默认 `"0"`） | 当同屏 AI Tank 数量超过上限时是否自动踢出多余 AI Tank (0/1) |
| `anne_tank_cap_max` | ConVar（默认 `"1"`） | 允许同时存在的最大 AI Tank 数量 |
| `anne_custom_finale_tank_rule` | ConVar（默认 `"1"`） | 三方图终章是否自动向 witch_and_tankifier 注入单事件克规则 (0/1) |
| `sm_kicktank` | 管理员指令 | Kick excess AI Tanks above anne_tank_cap_max （聊天框 `!kicktank`） |
