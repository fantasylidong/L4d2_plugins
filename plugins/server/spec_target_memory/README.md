# [ANNE-SRV-34] 旁观观战目标记忆与复活自动切回 (`spec_target_memory`)

> **定位**：自动记录每位纯旁观者手动选定的生还者观战目标（兼顾玩家 UserID 与生还者角色槽位），当该目标阵亡后重新复活、电击器救起或跨回合重建时，自动将旁观视角平滑切回原目标。

## 元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-SRV-34` |
| **所属分类** | 服管运营与竞技对抗（`plugins/server/spec_target_memory`） |
| **当前版本** | `1.1.0` |
| **作者 / 来源** | `morzlee` · 原创自研 |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | 无额外扩展依赖（纯 SourceMod 标准库实现，零 GameData 依赖） |
| **可选协同依赖** | 无 |
| **关联模块** | [`ANNE-SRV-32` (`specrates`)](../specrates/README.md) · [`ANNE-SRV-33` (`spec_listener`)](../spec_listener/README.md) |

## 直接下载（双轨直链）

| 下载项 | 适用场景 | 直接下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 推荐首次安装（解压覆盖至 `left4dead2/` 即可） | [`ANNE-SRV-34-spec_target_memory.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-34-spec_target_memory.zip) |
| **预编译二进制 (`l4d2_spec_target_memory.smx`)** | 单文件热更替换（放入 `addons/sourcemod/plugins/`） | [`l4d2_spec_target_memory.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/spec_target_memory/l4d2_spec_target_memory.smx) |
| **插件源码 (`l4d2_spec_target_memory.sp`)** | 代码审阅或二次开发 | [`l4d2_spec_target_memory.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/server/spec_target_memory/l4d2_spec_target_memory.sp) |

## 核心功能与设计细节

在 L4D2 原生引擎中，当旁观者正在跟随观看某位生还者时，一旦该生还者死亡，引擎会强制将旁观镜头跳到其他存活目标；即便原目标随后通过安全屋救援、电击器或新回合复活，镜头也不会自动切回，观赛与复盘体验极易被打断。本插件针对该痛点做了精细化状态跟踪：

1. **主动切人识别 vs 被动跳视角区分**：
   - 通过高频状态轮询区分“旁观者自己按键切换观战对象”与“因被观战生还者死亡/离场导致的引擎被动跳镜头”。只有旁观者主动切换到新存活生还者（或主动切入自由视角 `OBS_MODE_ROAMING`）时才更新记忆目标。
2. **UserID + 生还者角色槽位双重锚定**：
   - 对真人玩家优先按 `userid` 精确绑定（防止槽位复用串号）；对电脑 Bot 生还者额外记录 `m_survivorCharacter` 角色编号，即使 Bot 在过图重建或被真人接管后更换了实体槽位，也能准确找回对应角色并恢复第一/第三人称跟随视角。
3. **闲置（AFK）玩家安全隔离**：
   - 每轮自动扫描生还者 Bot 的 `m_humanSpectatorUserID`，对仅处于临时闲置状态（自身拥有生还者替身）的玩家完全跳过干预，仅服务真正的纯旁观者（Spectator）。
4. **独立诊断日志**：
   - 开启 `l4d2_spec_target_memory_debug 1` 后，所有目标记忆更新与复活切回判定均写入 `addons/sourcemod/logs/l4d2_spec_target_memory.log`，便于排查复杂多特/8 人生还者房间下的视角行为。

## 安装方法

1. **完整包一键安装（推荐）**：下载 [`ANNE-SRV-34-spec_target_memory.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-SRV-34-spec_target_memory.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. **单文件手动安装**：将 `l4d2_spec_target_memory.smx` 放入 `left4dead2/addons/sourcemod/plugins/`。
3. **加载生效**：重启服务器或执行 `sm plugins load l4d2_spec_target_memory`。

## 参数清单（ConVars）

| 参数名称 | 默认值 | 说明（核验自 `l4d2_spec_target_memory.sp`） |
| --- | --- | --- |
| `l4d2_spec_target_memory_enable` | `"1"` | 插件总开关（`1` = 记住旁观者主动选定的生还者目标并在其复活后自动切回；`0` = 关闭） |
| `l4d2_spec_target_memory_debug` | `"0"` | 调试日志开关（`1` = 将每次换人判定与切回结果写入 `logs/l4d2_spec_target_memory.log`） |
