# [ANNE-SRV-17] 动态服务器主机名 (`server_name`)

> **定位**：按服务端端口读取 hostname.txt 模板并实时拼接特感数量、刷特间隔、当前模式与自定义标签的动态服务器名管理器。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-17` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/server_name`） |
| **当前版本** | `1.4.8` |
| **作者 / 来源** | Sir, 东 · 深度定制增强 (Anne Adapted) |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外强依赖（纯 SourceMod 原生运行） |
| **可选协同模块** | `ANNE-SRV-43` |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（已按 `addons/sourcemod/...` 标准目录打包好二进制及全部配套资源，解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-17-server_name.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-17-server_name.zip) |
| **预编译二进制 (`server_name.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`server_name.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/server_name/server_name.smx) |
| **插件源码 (`server_name.sp`)** | 代码审阅或二次开发（放入 `addons/sourcemod/scripting/`） | [`server_name.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/server_name/server_name.sp) |
| **配置 / SQL 模板 (`hostname.txt.example`)** | 参考模板配置服务端或初始化表结构 | [`hostname.txt.example`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/hostname/hostname.txt.example) |

## 核心功能与解耦设计说明

- **一机多服共享配置**：根据当前 SRCDS 实例的 `hostport` 自动从 `configs/hostname/hostname.txt` 匹配对应端口的基础服名，无需为同一台机器的十几个端口维护不同启动参数。
- **实时反映房间难度状态**：当房内玩家投票修改特感上限、刷特秒数或加载竞技配置时，自动刷新服务器浏览器中的 `hostname` 标题。

## 安装方法

1. **完整包一键安装（推荐）**：下载上方 [`ANNE-SRV-17-server_name.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-17-server_name.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（已自动按 `addons/sourcemod/plugins/`、`gamedata/`、`translations/`、`configs/` 标准层级排布）。
2. **单文件手动安装**：下载 `server_name.smx` 放入 `left4dead2/addons/sourcemod/plugins/`；若上方下载表列出了配套的 `gamedata`、`translations` 或配置文件模板，请一并放入对应目录（首次使用 `.example` 配置模板时请复制并去掉 `.example` 后缀后按本服实际信息填写）。
3. **加载验证**：重启服务器或在服务端控制台执行 `sm plugins load server_name`，随后通过 `sm plugins list` 确认状态为运行中。

## 核心参数与指令（ConVars & Commands）

| 参数 / 指令 / 接口 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `sn_main_name` | ConVar（默认 `"电信服"`） | 插件运行参数 |
| `sn_hostname_format` | ConVar（默认 `"{hostname}{gamemode}"`） | 插件运行参数 |
| `sn_hostname_format1` | ConVar（默认 `"{Confogl}{AIDifficulty}{Full}{MOD}{AnneHappy}"`） | 插件运行参数 |
