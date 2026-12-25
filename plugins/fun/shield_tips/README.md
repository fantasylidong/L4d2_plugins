# [ANNE-FUN-10] 系统闲置/断连/参数变更刷屏提示屏蔽器 (`shield_tips`)

> **一句话定位**：轻量纯粹的聊天框降噪小插件——独立按需屏蔽 L4D2 引擎自带的“玩家进入闲置”、“玩家离开游戏”、“服务参数 `server_cvar` 变更”以及 SourceMod `[SM]` 系统提示刷屏。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-10` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/shield_tips`） |
| **当前版本** | `1.0.0` |
| **作者 / 来源** | 东 (`AnneHappy`) · 原创自研微插件 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **外部依赖** | 无任何第三方扩展依赖（纯官方内置 `usermessages` / 事件钩子） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 含 `ShieldTips.smx` 与说明文档，解压至 `left4dead2/` 即可 | [`ANNE-FUN-10-shield_tips.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-10-shield_tips.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件安装（放入 `addons/sourcemod/plugins/`） | [`ShieldTips.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/shield_tips/ShieldTips.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`ShieldTips.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/shield_tips/ShieldTips.sp) |

---

## 三、核心功能与解耦设计

在多特或动态难度服务器中，动态调参插件频繁修改 ConVar、玩家频繁切闲置（`!away`/`!s`）或由自定义进退服播报插件接管连接提示时，引擎原生提示会导致聊天框严重刷屏甚至重复打印两条退服通知。本微插件将 4 类常见系统噪声拆为独立开关：
1. **屏蔽原生闲置提示 (`#L4D_idle_spectator`)**：配合自定义切队/闲置插件时不再满屏刷系统黄字。
2. **屏蔽 `server_cvar` 变更广播**：动态难度或回合配置切换 ConVar 时不向普通玩家刷参数改动通知。
3. **屏蔽原生 `player_disconnect` 广播**：适合已安装自定义中文进退服播报插件（如 `anne_connect_announce`）的服务器消除重复退服提示。
4. **控制 SourceMod `[SM]` 系统通知可见范围**：可设为仅向管理员显示 `[SM]` 操作广播，或对全员隐藏。

---

## 四、安装步骤

1. 下载 [`ANNE-FUN-10-shield_tips.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-10-shield_tips.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. 重启服务器或执行 `sm plugins load ShieldTips`，按需在 `server.cfg` 中调整下方 4 个 ConVar。

---

## 五、核心参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sms_game_idle_notify_block` | `1` | 是否屏蔽游戏自带的玩家进入闲置提示（`1`=屏蔽，`0`=保留原版） |
| `sms_cvar_change_notify_block` | `1` | 是否屏蔽游戏自带的服务端 `server_cvar` 参数更改广播（`1`=屏蔽，`0`=保留原版） |
| `sms_game_disconnect_notify_block` | `1` | 是否屏蔽游戏自带的玩家离开服务器提示（`1`=屏蔽，`0`=保留原版；未装自定义退服播报插件时可改 `0`） |
| `sms_sourcemod_sm_notify_admin` | `0` | SourceMod 平台自带 `[SM]` 提示过滤策略（`1`=仅向管理员显示，`0`=对所有人屏蔽） |
