# [ANNE-FUN-01] 堡垒之夜舞蹈与表情动作 (`fortnite_emotes`)

> **一句话定位**：在 Left 4 Dead 2 中播放丰富的《堡垒之夜》舞蹈与表情动画，已统一合入**跳舞中途切换队伍导致原 Bot 僵死无法移动的修复**以及 **ReadyUp 开局倒计时自动终止防错位传送适配**。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-01` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/fortnite_emotes`） |
| **当前版本** | `2020-anne` |
| **作者 / 来源** | Kodua, Franc1sco franug, TheBO$$, Foxhound · 东（Anne 切队 Bot 僵死修复 & ReadyUp 合一适配） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **配套资源** | 内置 `models/player/custom_player/foxhound/fortnite_dances_emotes_ok.{mdl,vvd,dx90.vtx}` 骨骼动画模型与多语言翻译 `fnemotes.phrases.txt` |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + 全语种翻译 + `models/` 骨骼动画模型，解压至 `left4dead2/` 即可） | [`ANNE-FUN-01-fortnite_emotes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-01-fortnite_emotes.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`fornite_l4d.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/fortnite_emotes/fornite_l4d.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`fornite_l4d.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/fortnite_emotes/fornite_l4d.sp) |
| **中文翻译文件 (`.txt` Raw)** | 放入 `addons/sourcemod/translations/`（及 `chi/`） | [`fnemotes.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/fnemotes.phrases.txt) · [`chi/fnemotes.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/fnemotes.phrases.txt) |

---

## 三、Anne 定制修复与合一架构说明

旧版仓库曾将舞蹈插件维护成普通版 `fornite_l4d.sp` 与对抗版 `fornite_l4d_readyup.sp` 两套分支；本版本已将两者**无耦合合一**：
1. **修复跳舞中切换队伍导致生还者 Bot 无法移动 Bug**：在玩家切队、闲置接管或断开时立即清理虚拟父实体绑定与 `MOVETYPE_NONE` 锁定状态，恢复接管 Bot 的正常寻路移动。
2. **原生零依赖兼容 `ReadyUp` 准备插件**：无需编译期 `#include <readyup>` 硬依赖，自动响应 `OnRoundLiveCountdownPre` 转发——在对抗/药役准备结束进入倒计时瞬间自动打断舞蹈，彻底解决玩家在安全屋外跳舞导致开局被传送到异常坐标的问题。
3. **服务端骨骼判定资源随包集成**：完整包已附带服务端播放骨骼动画必需的 `fortnite_dances_emotes_ok.mdl` 模型文件（若客户端需看到自定义动作和听到伴奏，请配合 FastDL 或创意工坊舞蹈资源包并按需开启 `sm_emotes_add_downloads`）。

---

## 四、安装步骤

1. 下载 [`ANNE-FUN-01-fortnite_emotes.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-01-fortnite_emotes.zip)，直接解压覆盖至服务端 `left4dead2/` 目录（自动就位 `addons/sourcemod/plugins/fornite_l4d.smx`、`addons/sourcemod/translations/*fnemotes.phrases.txt` 与 `models/player/custom_player/foxhound/*`）。
2. 重启服务器或执行 `sm plugins load fornite_l4d`（换图生效模型预缓存）。

---

## 五、指令与参数（Commands & ConVars）

### 1. 玩家与管理员指令

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `!emotes` / `!emote` | 全体玩家（可配） | 打开表情动作选择菜单，或按编号直接播放表情 |
| `!dances` / `!dance` | 全体玩家（可配） | 打开堡垒之夜舞蹈菜单，或按编号直接开始跳舞 |
| `!setemotes` / `!setdances` | `ADMFLAG_GENERIC` | 管理员指定目标玩家播放指定表情或舞蹈 |

### 2. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `sm_emotes_sounds` | `1` | 是否启用舞蹈伴奏音效（`1`=开启，`0`=关闭） |
| `sm_emotes_soundvolume` | `1.0` | 舞蹈音效音量倍率 |
| `sm_emotes_cooldown` | `2.0` | 两次使用表情/舞蹈之间的冷却秒数（`0` 或 `-1` 无冷却） |
| `sm_emotes_speed` | `0.80` | 舞蹈骨骼动画播放速率（原版默认 `1.0`，`0.80` 节奏更自然） |
| `sm_emotes_admin_flag_menu` | `""` | 使用表情菜单所需的管理员权限标志（留空 `""` 表示所有玩家可用） |
| `sm_dances_admin_flag_menu` | `""` | 使用舞蹈菜单所需的管理员权限标志（留空 `""` 表示所有玩家可用） |
| `sm_emotes_hide_weapons` | `0` | 跳舞期间是否隐藏手中武器（`1`=是，`0`=否） |
| `sm_emotes_hide_enemies` | `0` | 跳舞期间是否隐藏敌方阵营玩家（`1`=是，`0`=否） |
| `sm_emotes_teleportonend` | `0` | 舞蹈结束时是否精确传回起舞坐标（`1`=是，`0`=否） |
| `sm_emotes_add_downloads` | `0` | 是否由插件向下载表写入全部模型与音乐文件（配合 FastDL 时可置 `1`） |
