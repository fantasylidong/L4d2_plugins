# [ANNE-SRV-33] 旁观者全队语音监听面板 (`spec_listener`)

> **定位**：允许处于旁观者（Spectator）阵营的玩家在关闭全局语音（`sv_alltalk 0`）的竞技对抗或多特房间中自由开关收听生还者与特感双方的队内语音，支持跨会话 Cookie 记忆。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-33` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/spec_listener`） |
| **当前版本** | `3.0` |
| **作者 / 来源** | waertf, bear, bman, lechuga · 社区适配版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `clientprefs`（SourceMod 官方内置 Client Cookies 扩展） |
| **可选协同依赖** | `readyup`（打开监听菜单时自动临时隐藏准备面板，关闭后自动恢复） · `pause`（暂停期间面板自动避让） |
| **关联模块** | [`ANNE-SRV-32` (`specrates`)](../specrates/README.md) · [`ANNE-SRV-34` (`spec_target_memory`)](../spec_target_memory/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（含预编译 `.smx` 与 6 语种翻译文件，解压覆盖至 `left4dead2/`） | [`ANNE-SRV-33-spec_listener.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-33-spec_listener.zip) |
| **预编译二进制 (`SpecListener.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`SpecListener.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/spec_listener/SpecListener.smx) |
| **插件源码 (`SpecListener.sp`)** | 代码审阅或二次开发 | [`SpecListener.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/spec_listener/SpecListener.sp) |
| **多语言翻译 (`SpecListener.phrases.txt`)** | 基础翻译文件（完整 `chi/zho/jp/ko/vi` 多语种见 `.zip` 包） | [`SpecListener.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/SpecListener.phrases.txt) |

## 核心功能与架构特点

- **旁观专属跨队语音监听 (`VOICE_LISTENALL`)**：
  - 当玩家切入旁观席（Team 1）时，自动读取其 `sm_listen_status` Cookie 偏好（默认开启），通过 `SetClientListeningFlags(client, VOICE_LISTENALL)` 赋予收听全服语音能力。
  - 一旦玩家切回生还者（Team 2）或感染者（Team 3），立即自动重置回 `VOICE_NORMAL`，严格防止对局中窃听敌方队内语音。
- **`sv_alltalk` 变更联动守护**：
  - 监听 `sv_alltalk` ConVar 变动（如 ReadyUp 准备阶段结束切回 `sv_alltalk 0` 时），自动为在场旁观者重新恢复 `VOICE_LISTENALL` 标志，避免开局瞬间旁观者丢失语音监听。
- **ReadyUp / Pause 面板无冲突避让**：
  - 通过 `#undef REQUIRE_PLUGIN` 软联动 `readyup` 与 `pause`：当旁观者在准备或暂停阶段输入 `!listen` 呼出菜单时，自动向客户端发送 `sm_hide` 隐藏面板，选择完毕或关闭菜单后再自动执行 `sm_show` 恢复显示。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-33-spec_listener.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-33-spec_listener.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **单文件手动安装**：
   - 将 `SpecListener.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
   - 将 `translations/` 下的 `SpecListener.phrases.txt`（含 `chi/`、`zho/`、`jp/`、`ko/`、`vi/` 子目录）放入 `left4dead2/addons/sourcemod/translations/`。
3. **加载生效**：重启服务器或执行 `sm plugins load SpecListener`。

## 参数与指令清单（Commands & Cookies）

| 指令 / Cookie 名称 | 类型 | 说明（核验自 `SpecListener.sp`） |
| --- | --- | --- |
| `sm_listen` (`!listen`) | 旁观玩家指令 | 无参数时打开旁观语音监听交互菜单（开启 / 关闭 / 查看当前状态） |
| `sm_listen enable` | 旁观玩家指令 | 直接开启旁观全队语音监听并写入个人 Cookie |
| `sm_listen disable` | 旁观玩家指令 | 直接关闭旁观全队语音监听并写入个人 Cookie |
| `sm_listen status` | 旁观玩家指令 | 在聊天框打印当前旁观语音监听状态 |
| `sm_listen_status` | ClientPrefs Cookie | 持久化保存每位玩家的旁观语音监听开关状态（`"1"` 开启 / `"0"` 关闭） |
