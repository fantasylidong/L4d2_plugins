# [ANNE-FIX-27] 服务端命令缓冲区溢出（Cbuf_AddText）修复 (`command_buffer_fix`)

> 一句话定位：通过 `DHooks` 监控引擎 `CCommandBuffer::InsertCommand` 返回值，当服务器在开服或加载大型竞技模式（如 Confogl / AnneHappy 多层 `.cfg` 及上百个插件 `AutoExecConfig`）触发 `Cbuf_AddText: buffer overflow` 缓冲区满载时，自动捕获溢出指令并在下一帧分批重放刷写，彻底根治部分 ConVar 因缓冲区溢出静默回退默认值的隐蔽故障。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FIX-27` |
| **所属分类** | 漏洞修复与稳定防护（`plugins/fixes/command_buffer_fix`） |
| **插件文件名** | `command_buffer.sp` → `command_buffer.smx` |
| **当前版本** | `2.9.1` |
| **作者 / 来源** | SilverShot, Peace-Maker · AnneHappy 零拷贝正常路径降耗优化版 |
| **编译平台** | **跨平台 (`Linux / Windows` 含双端 GameData)** \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12.0` |
| **必需依赖** | `dhooks` |
| **配套 GameData** | [`gamedata/command_buffer.games.txt`](../../../gamedata/command_buffer.games.txt)（含 L4D2 Linux & Windows 双端签名） |

## 直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx` 与 `gamedata/command_buffer.games.txt`，解压至 `left4dead2/`） | [`ANNE-FIX-27-command_buffer_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-27-command_buffer_fix.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`command_buffer.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/command_buffer_fix/command_buffer.smx) |
| **插件源码 (`.sp` Raw)** | 源码审阅或二次开发 | [`command_buffer.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fixes/command_buffer_fix/command_buffer.sp) |
| **配套 GameData (`.txt` Raw)** | 必装签名文件（放入 `addons/sourcemod/gamedata/`） | [`command_buffer.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/command_buffer.games.txt) |

## 核心功能与 Anne 增强说明

1. **根治多插件服大型模式切换参数丢失**：
   - Source 引擎服务端单帧命令环形缓冲区容量固定（8KB）。当上百个插件同时 `AutoExecConfig` 或通过 `confogl_match.cfg` / `shared_cvars.cfg` 一次性灌入数百条 `sm_cvar` 时，超出 8KB 的尾部指令会被引擎打印 `Cbuf_AddText: buffer overflow` 后**直接丢弃**，导致排在后面的刷特时间、武器伤害或 Tank 血量参数莫名失效！
   - 本插件在 `CCommandBuffer::InsertCommand` 返回 `false`（插入失败）时自动将失败指令推入动态队列并覆写返回 `true` 抑制报错，在下一帧通过 `InsertServerCommand` + 逐条 `ServerExecute()` 严格按原始顺序保真执行。
2. **Anne `2.9.1` 正常路径零拷贝优化**：
   - 原版采用 `Pre + Post` 双 Detour，对服务器上执行的**每一条**正常控制台命令都在 `Pre` 钩子无条件执行一次 8KB 大字符串跨语言拷贝（`DHookGetParamString`）。
   - Anne `2.9.1` 利用 `CCommandBuffer::InsertCommand` 在返回前不会修改入参 `const char *pArgS` 的特性，**彻底移除了 `Pre` Detour**，仅保留单个 `Post` Detour：当 `bSuccess == true`（99.999% 的正常情况）时首行直接 `MRES_Ignored` 返回，**仅在真正发生溢出的极端帧才读取参数字符串**！

## 安装方法

1. 确保服务器已启用 `DHooks` 扩展。
2. 下载 [`ANNE-FIX-27-command_buffer_fix.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FIX-27-command_buffer_fix.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器（建议随服常驻启动，确保开服首轮配置加载即受保护）。

## 核心参数与指令（ConVars & Commands）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `command_buffer_version` | `2.9.1` | 只读版本号标识（生产构建 `DEBUGGING 0`，加载即全自动守护命令缓冲区） |
