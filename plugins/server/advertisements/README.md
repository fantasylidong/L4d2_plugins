# [ANNE-SRV-44] 多语言定时公告与彩色变量轮播系统 (`advertisements`)

> **定位**：支持聊天框（`chat`）、屏幕中央（`center`）、底部提示框（`hint`）、左侧面板（`menu`）与左上角弹窗（`top`）五大通道的定时公告轮播插件，Anne 定制扩展了按客户端语言动态渲染 `*_phrase` 翻译短语及 `0.5.x` 旧配置语法无缝兼容。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-44` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/advertisements`） |
| **当前版本** | `2.2.0` |
| **作者 / 来源** | Tsunami, `AnneHappy`（多语言 `*_phrase` 与旧格式兼容扩展） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无第三方扩展硬依赖 |
| **可选协同依赖** | `mapchooser`（SourceMod 官方内置插件，启用时 `{nextmap}` 自动感知投票未结束状态） |
| **关联模块** | [`ANNE-SRV-39` (`global_chat`)](../global_chat/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx`、脱敏 `advertisements.txt.example` 与 5 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-44-advertisements.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-44-advertisements.zip) |
| **预编译二进制 (`advertisements.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`advertisements.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/advertisements/advertisements.smx) |
| **主入口源码 (`advertisements.sp`)** | 主源码（颜色表子模块位于 `advertisements/{chatcolors,topcolors}.sp`） | [`advertisements.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/advertisements/advertisements.sp) |
| **脱敏配置模板 (`advertisements.txt.example`)** | 通用占位公告示例（重命名为 `addons/sourcemod/configs/advertisements.txt`） | [`advertisements.txt.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/advertisements/advertisements.txt.example) |
| **多语言翻译 (`advertisements.phrases.txt`)** | 基础翻译文件（完整 `chi/zho/jp/ko` 多语种见 `.zip` 包） | [`advertisements.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/advertisements.phrases.txt) |

## 核心功能与 Anne 多语言增强说明

1. **客户端千人千面多语言公告（`*_phrase` 扩展）**：
   - 原版 `Advertisements 2.x` 的配置文件只能写死单语种文本，当国际玩家进服时无法看到对应语言提示。
   - Anne 增强版为全部 5 种通道新增了 `chat_phrase`、`center_phrase`、`hint_phrase`、`menu_phrase`、`top_phrase`（以及兼容 `0.5.x` 的 `phrase` 字段）：若该短语在 `advertisements.phrases.txt` 中存在，插件按每位在线玩家的客户端语言（简体中文 `chi`、繁体中文 `zho`、日语 `jp`、韩语 `ko`、英语 `en`）单独格式化 `%T` 后再解析色彩与动态变量；短语不存在时平滑回退到 `chat`/`center` 原文。
2. **动态运行时变量与任意 ConVar 插值**：
   - 内置 `{currentmap}`、`{nextmap}`、`{date}`、`{time}`、`{time24}`、`{timeleft}` 动态占位符，并支持直接书写 `{任意ConVar名}`（如 `{hostname}`、`{sv_tags}`）实时替换为服务器当前参数值。
   - 支持 `{default}`、`{green}`、`{lightgreen}`、`{olive}`、`{teamcolor}` 等 L4D2 聊天色彩标签及 `\n` 多行自动分句发送。
3. **按管理员权限定向可见（`flags`）**：
   - `"flags" ""`：仅管理员可见；
   - `"flags" "a"`（或指定权限标志组合）：对拥有该标志及 `z` 权限的玩家**隐藏**（例如仅向非 VIP 普通玩家展示新手引导提示）；
   - 不写 `flags`（默认 `"none"`）：全体真人玩家可见。
4. **脱敏开箱示例配置**：
   - 随包提供的 `advertisements.txt.example` 已清理全部私有群号与域名，仅保留干净通用的章节时间、模式切换与常用指令提示模板。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-44-advertisements.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-44-advertisements.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **启用配置文件**（重要：插件启动若找不到 `configs/advertisements.txt` 会主动 `SetFailState` 提示缺文件）：
   - 将 `left4dead2/addons/sourcemod/configs/advertisements.txt.example` 复制并重命名为 `advertisements.txt`，按自己服务器需求编辑公告内容。
3. **加载生效**：重启服务器或执行 `sm plugins load advertisements`（修改公告文本后执行 `sm_advertisements_reload` 即可热生效）。

## 参数与指令清单（ConVars & Commands）

| 参数 / 指令名称 | 默认值 / 类型 | 说明（核验自 `advertisements.sp`） |
| --- | --- | --- |
| `sm_advertisements_enabled` | `"1"` | 启用或暂停定时公告轮播（`1` 开启 / `0` 关闭） |
| `sm_advertisements_file` | `"advertisements.txt"` | 位于 `addons/sourcemod/configs/` 下读取的公告配置文件名（修改此 ConVar 会自动立即重新解析） |
| `sm_advertisements_interval` | `"30"` | 两条定时公告之间的轮播间隔秒数（修改后自动重置定时器） |
| `sm_advertisements_random` | `"0"` | 轮播顺序模式（`0` = 按配置键值顺序循环播放；`1` = 每次加载时随机洗牌乱序播放） |
| `sm_advertisements_version` | `"2.2.0"` | 插件版本号标识 |
| `sm_advertisements_reload` | 服务端控制台指令 | 无需重启插件，立即重新读取并解析 `advertisements.txt` 公告配置 |
