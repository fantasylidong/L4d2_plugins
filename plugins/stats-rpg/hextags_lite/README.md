# [ANNE-STA-06] HexTags Lite 轻量级积分与身份称号系统 (`hextags_lite`)

> 一句话定位：专为 L4D2 重写的高性能轻量级聊天称号插件，**无需 `chat-processor`、无需 `SteamWorks` / `geoip`**，兼容 `hextags` 核心 Native 接口并原生支持 `l4d_stats` 积分段位与 `!setch` 自定义称号。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-STA-06` |
| **所属分类** | 积分统计、RPG 商店与称号 HUD（`plugins/stats-rpg/hextags_lite`） |
| **当前版本** | `1.0.4` |
| **作者 / 来源** | 东 (`fantasylidong`) · 原创轻量重写 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `clientprefs`（SourceMod 内置） |
| **可选联动** | [`ANNE-STA-01` (`l4d_stats`)](../l4d_stats/README.md)（`#积分段位` 与 `{score}` 变量） · [`ANNE-STA-03` (`anne_rpg`)](../anne_rpg/README.md) · [`ANNE-STA-04` (`rpg_cosmetics_tags`)](../rpg_cosmetics_tags/README.md) |
| **互斥提示** | 与完整版 [`ANNE-STA-07` (`hextags`)](../hextags/README.md) 同注册 `"hextags"` 库，**请只启用其中一个（强烈推荐大多数服务器使用本 Lite 版）** |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `hextags_lite.smx`、脱敏配置模板 `hextags_lite.cfg.example`、多语言翻译与 `hextags.inc`） | [`ANNE-STA-06-hextags_lite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-06-hextags_lite.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件放入 `addons/sourcemod/plugins/` | [`hextags_lite.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/hextags_lite/hextags_lite.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`hextags_lite.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/stats-rpg/hextags_lite/hextags_lite.sp) |
| **配置模板 (`.cfg.example` Raw)** | 复制重命名为 `addons/sourcemod/configs/hextags_lite.cfg` | [`hextags_lite.cfg.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/hextags_lite.cfg.example) |

## 核心功能与解耦优势

- **零外部聊天框架依赖**：直接基于 `OnClientSayCommand` 处理玩家发言与命令静默过滤（仅白名单命令如 `!vote`、`!rtv` 显示在公屏，其余 `!` / `/` 指令自动静默执行防刷屏），省去 `chat-processor` 的消息重发开销。
- **丰富的选择器支持**：支持 `STEAM_1:...` 专属 SteamID（自动兼容 `STEAM_0` / `STEAM_1` 互认）、管理员单字符权限位（如 `"z"`）、管理员组（`@GroupName`）、`#100000` 积分门槛段位、`human` / `bot` 与 `Default` 兜底段位，支持 `{time}` 与 `{score}` 动态变量替换。
- **100% 兼容 RPG 自定义称号 API**：完整实现 `HexTags_GetClientTag`、`HexTags_SetClientTag`、`HexTags_ResetClientTag` 与 `HexTags_OnTagsUpdated` 转发，无缝对接 `anne_rpg` 或独立的 `rpg_cosmetics_tags`。

## 安装方法

1. 下载 [`ANNE-STA-06-hextags_lite.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-STA-06-hextags_lite.zip) 解压至 `left4dead2/` 目录。
2. 将 `addons/sourcemod/configs/hextags_lite.cfg.example` 复制一份并重命名为 `addons/sourcemod/configs/hextags_lite.cfg`，按需修改段位称号与个人定制称号。
3. 执行 `sm plugins load hextags_lite`。

## 核心指令（Commands）

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `!ch` / `!chenghao` / `!tagslist` | 所有玩家 | 打开个人可用称号列表并刷新佩戴 |
| `!toggletags` | 所有玩家 | 切换是否隐藏/显示自己的聊天称号（偏好自动保存至 Cookie） |
| `sm_reloadtags` | 通用管理员 (`b`) | 热重载 `configs/hextags_lite.cfg` 并立即刷新全服在线玩家称号 |
