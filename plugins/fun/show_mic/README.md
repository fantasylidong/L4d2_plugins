# [ANNE-FUN-07] 玩家开麦状态屏幕提示与头顶标识 (`show_mic`)

> **一句话定位**：实时检测正在按住麦克风说话的玩家，在屏幕中央文字区清晰展示当前发言者列表，并支持可选在发言者头顶显示趣味麦克风/喇叭模型提示。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-07` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/show_mic`） |
| **当前版本** | `1.9` |
| **作者 / 来源** | SupermenCJ & Harry Potter · Anne 适配版 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `left4dhooks`（含 `dhooks` 及 [`gamedata/left4dhooks.l4d2.txt`](../../../gamedata/left4dhooks.l4d2.txt)）、官方内置 `basecomm` |
| **可选联动** | `ThirdPersonShoulder_Detect`（开启头顶喇叭模型时，用于在玩家切第三人称时向本人同步显示） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + `left4dhooks.l4d2.txt` + 全语种 `show_mic.phrases.txt`，解压至 `left4dead2/` 即可） | [`ANNE-FUN-07-show_mic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-07-show_mic.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`show_mic.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/show_mic/show_mic.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`show_mic.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/show_mic/show_mic.sp) |

---

## 三、核心特性说明

- **多人多人房快速识别谁在开麦**：在 8 人以上多特合作或药役对抗混战中，原版右下角语音框经常截断或被 HUD 遮挡；本插件实时汇总当前正在发言的玩家昵称并在屏幕中央展示。
- **自动过滤被禁言玩家**：联动 SourceMod `BaseComm_IsClientMuted`，已被管理员禁麦的玩家即使按键也不会触发开麦提示刷屏。
- **可选头顶立体标识**：将 `show_mic_center_hat_enable` 设为 `1` 后，发言玩家头顶会浮现立体标识模型（第一人称对本人自动隐藏不挡视野）。

---

## 四、安装步骤

1. 确保服务器已安装 `left4dhooks` 插件与 `dhooks` 扩展。
2. 下载 [`ANNE-FUN-07-show_mic.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-07-show_mic.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 重启服务器或执行 `sm plugins load show_mic`（自动生成 `cfg/sourcemod/show_mic.cfg`）。

---

## 五、核心参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `show_mic_center_text_enable` | `1` | 是否在屏幕中央文字区显示当前正在开麦说话的玩家姓名（`1`=开启，`0`=关闭） |
| `show_mic_center_hat_enable` | `0` | 是否在正在开麦说话的生还者头顶显示立体模型标识（`1`=开启，`0`=关闭） |
| `show_mic_version` | `"1.9"` | 插件版本号只读标识 |
