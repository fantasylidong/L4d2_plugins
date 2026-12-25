# [ANNE-FUN-09] 恢复生还者经典互动语音 (`restore_vocalize`)

> **一句话定位**：恢复《最后一战》（The Last Stand）官方更新中在非生存/对抗特定场景下被屏蔽或阉割的一代与二代生还者经典 `vocalize` 趣味语音台词（大笑、欢呼、嘲讽、口哨等）。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-09` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/restore_vocalize`） |
| **当前版本** | `1.2.1` |
| **作者 / 来源** | Forgetest · Anne 适配收录 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需前置插件** | [`ANNE-FUN-08` (`sceneprocessor`)](../sceneprocessor/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 含 `tls_restore_vocalize.smx` 与说明文档，解压至 `left4dead2/` 即可 | [`ANNE-FUN-09-restore_vocalize.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-09-restore_vocalize.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`tls_restore_vocalize.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/restore_vocalize/tls_restore_vocalize.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`tls_restore_vocalize.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/restore_vocalize/tls_restore_vocalize.sp) |

---

## 三、核心功能与解耦设计

- **精准补回被 TLS 更新拦截的角色台词**：针对 Nick、Ellis、Coach、Rochelle 以及一代四人组（Bill、Zoey、Louis、Francis）在 TLS 更新后失效的高人气互动语音指令（如 `PlayerLaugh`、`PlayerTaunt`、`PlayerHurrah`、`PlayerDeath` 等），通过 `SceneProcessor` 的 `OnVocalizeCommand` 拦截并直接映射播放对应的原生 `.vcd` 场景文件。
- **模块化分层**：底层场景实体生命周期管理交由 [`ANNE-FUN-08` (`sceneprocessor`)](../sceneprocessor/README.md) 统一负责，本插件专注维护 8 名生还者的 `.vcd` 语音映射表，互不干扰、零客户端下载。

---

## 四、安装步骤

1. **先安装前置库**：下载并安装 [`ANNE-FUN-08-sceneprocessor.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-08-sceneprocessor.zip)。
2. **安装本插件**：下载 [`ANNE-FUN-09-restore_vocalize.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-09-restore_vocalize.zip)，解压覆盖至服务端 `left4dead2/` 目录。
3. 执行 `sm plugins load sceneprocessor` 与 `sm plugins load tls_restore_vocalize` 即可在游戏内使用快捷键语音轮盘或 `vocalize` 命令触发全部经典台词。

---

## 五、参数与指令（ConVars & Commands）

本插件为**零配置开箱即用**设计，无独立 ConVar；是否允许客户端控制台直接发送 `vocalize` 命令由前置插件 `sceneprocessor` 的 `sceneprocessor_jailbreak_vocalize`（默认 `1`）统一控制。
