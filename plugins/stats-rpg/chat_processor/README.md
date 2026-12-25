# [ANNE-STA-05] Chat-Processor 聊天消息格式化底座 (`chat_processor`)

> 一句话定位：拦截 `SayText2` 聊天用户消息并对外分发 `CP_OnChatMessage` 钩子与色彩标签渲染的聊天处理底层框架（完整版 `hextags` 的前置依赖）。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-05` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/chat_processor`） |
| **当前版本** | `2.2.9` |
| **作者 / 来源** | `Drixevel` · L4D2 适配版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外扩展依赖 |
| **选装建议** | 仅在使用完整版 [`ANNE-STA-07` (`hextags`)](../hextags/README.md) 时需要安装；若选用轻量版 [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md)，则**无需安装**本插件 |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `chat-processor.smx`、`configs/chat_processor.cfg`、多语言翻译与 `.inc`） | [`ANNE-STA-05-chat_processor.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-05-chat_processor.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`chat-processor.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/chat_processor/chat-processor.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`chat-processor.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/chat_processor/chat-processor.sp) |
| **公共头文件 (`.inc` Raw)** | 供聊天插件编译调用 | [`chat-processor.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/chat-processor.inc) |

## 核心功能与解耦说明

- **统一接管 `SayText2` 用户消息**：支持死亡聊天可见性控制、跨阵营聊天控制、玩家名称与聊天内容色彩标签解析与剥离。
- **按需选装**：Anne 生产服现已推出无需依赖 `chat-processor` 的轻量高性能称号插件 [`ANNE-STA-06` (`hextags_lite`)](../hextags_lite/README.md)。只有在你需要完整版 `hextags` 的复杂选择器（如 GeoIP 国家/Steam 群组/匿名模式）或其他依赖 `chat-processor` 库名的第三方聊天插件时，才需要加载本插件。

## 安装方法

1. 下载 [`ANNE-STA-05-chat_processor.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-05-chat_processor.zip) 解压覆盖至 `left4dead2/` 目录。
2. 重启服务器或执行 `sm plugins load chat-processor`。

## 核心参数与指令（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sm_chatprocessor_status` | `1` | 插件总开关（`1`=开启，`0`=关闭） |
| `sm_chatprocessor_config` | `"configs/chat_processor.cfg"` | 游戏聊天消息格式映射配置文件路径 |
| `sm_chatprocessor_process_colors_default` | `1` | 默认是否解析消息中的颜色标签 |
| `sm_chatprocessor_strip_colors` | `0` | 是否在分发前剥离玩家手动输入的颜色代码 |
| `sm_chatprocessor_colors_flag` | `"b"` | 开启剥离后允许使用颜色代码的管理员权限标志 |
| `sm_chatprocessor_deadchat` | `1` | 是否允许阵亡玩家发言被存活玩家看到 |
| `sm_chatprocessor_allchat` | `1` | 是否允许双方阵营互通聊天 |
| `sm_chatprocessor_restrictdeadchat` | `0` | 是否完全禁止阵亡玩家打字发言 |
