# [ANNE-FUN-08] 角色语音场景处理器基础库 (`sceneprocessor`)

> **一句话定位**：用于监听、拦截、取消或主动触发 Left 4 Dead 2 角色语音演出场景（`instanced_scripted_scene`）与控制台 `vocalize` 指令的底层前置库插件。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-08` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/sceneprocessor`） |
| **当前版本** | `1.0.1` |
| **作者 / 来源** | Buster `"Mr. Zero"` Nielsen |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **对外提供库** | 注册插件库 `sceneprocessor`（头文件 [`include/sceneprocessor.inc`](../../../include/sceneprocessor.inc)），供 [`ANNE-FUN-09` (`restore_vocalize`)](../restore_vocalize/README.md) 等语音插件依赖调用 |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + `include/sceneprocessor.inc`，解压至 `left4dead2/` 即可） | [`ANNE-FUN-08-sceneprocessor.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-08-sceneprocessor.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`sceneprocessor.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/sceneprocessor/sceneprocessor.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`sceneprocessor.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/sceneprocessor/sceneprocessor.sp) |
| **公共头文件 (`.inc` Raw)** | 供下游语音插件 `#include <sceneprocessor>` 编译调用 | [`sceneprocessor.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/sceneprocessor.inc) |

---

## 三、核心能力与解耦说明

1. **解除 L4D2 控制台 `vocalize` 时间戳校验锁 (`sceneprocessor_jailbreak_vocalize`)**：Valve 在 L4D2 中为 `vocalize` 命令附加了地图启动时间戳哈希以禁止玩家在控制台直接绑定快捷键发语音；本插件自动补齐合法时间戳转发，使玩家自定义的 `bind x "vocalize PlayerLaugh"` 重新生效。
2. **完整的场景生命周期 API**：向上层插件暴露 `OnSceneStageChanged`、`OnVocalizeCommand` Forward 以及 `GetSceneStage`、`GetSceneFile`、`GetSceneActor`、`CancelScene`、`PerformScene`、`PerformSceneEx` Native，将底层实体与字符串表细节完全解耦封装。

---

## 四、安装步骤

1. 下载 [`ANNE-FUN-08-sceneprocessor.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-08-sceneprocessor.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. 若需恢复《最后一战》更新屏蔽的生还者经典大笑/嘲讽台词，请同时安装下游配套插件 [`ANNE-FUN-09` (`restore_vocalize`)](../restore_vocalize/README.md)。

---

## 五、核心参数（ConVars）

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sceneprocessor_jailbreak_vocalize` | `1` | 是否允许玩家像一代一样直接在控制台/快捷键使用 `vocalize <语音名>`（`1`=允许，`0`=保持原版限制） |
| `sceneprocessor_version` | `"1.0.1"` | Scene Processor 插件版本只读标识 |
