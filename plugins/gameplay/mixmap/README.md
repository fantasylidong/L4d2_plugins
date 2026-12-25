# [ANNE-GP-35] 随机混合地图组投票与跨战役连打 (`mixmap`)

> **一句话定位**：支持玩家发起内置投票从官图/三方图/乱序预设池中抽取 5 图混合赛程（或由管理员手动编排任意跨战役地图序列），跨章节自动保留对抗总比分与落后换边，并已原生适配合作战役、标准对抗与 [`versus_coop_mode`](../versus_coop_mode/README.md)。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-35` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/mixmap`） |
| **当前版本** | `2.5.1-anne` |
| **作者 / 来源** | Bred, Hitomi（参考 CMT）· 东（Anne 修复 `sm_nextmap` 参数残留与 `versus_coop_mode` 换章兼容） |
| **编译平台** | 跨平台（`Linux / Windows` 含双端 GameData \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | `builtinvotes` 扩展、`left4dhooks`（复用 `gamedata/left4dhooks.l4d2.txt` 中的 `CTerrorGameRules::SetCampaignScores` 签名） |
| **可选联动** | [`ANNE-GP-33` (`versus_coop_mode`)](../versus_coop_mode/README.md)（自动识别单回合战役化换图）· `l4d2_playstats`（可选调用统计播报） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx`、`left4dhooks.l4d2.txt`、6 语种翻译及 `cfg/mixmap/*` 6 套预设地图池与简称表，解压至 `left4dead2/` 即可） | [`ANNE-GP-35-mixmap.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-35-mixmap.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_mixmap.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/mixmap/l4d2_mixmap.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_mixmap.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/mixmap/l4d2_mixmap.sp) |
| **GameData 签名 (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/` | [`left4dhooks.l4d2.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/left4dhooks.l4d2.txt) |
| **多语言翻译 (`.phrases.txt` Raw)** | 放入 `addons/sourcemod/translations/`（及 `chi/`、`zho/` 等目录） | [`l4d2_mixmap.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/l4d2_mixmap.phrases.txt) · [`chi/l4d2_mixmap.phrases.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/translations/chi/l4d2_mixmap.phrases.txt) |

---

## 三、核心功能与 Anne 定制修复说明

1. **按章节位次/乱序标签池随机组图 + 同战役上限防重**：
   - 通过 `cfg/mixmap/*.cfg` 中的 `sm_addmap <地图代码> <标签>` 与 `sm_tagrank <标签> <顺位>` 自由构建抽签池；随包内置 6 套开箱即用预设：
     - `default`：精选官方战役按 `m1 → m2 → m3 → m4 → finale` 顺序随机抽取 5 关；
     - `do` (`disorderdefault`)：精选官图首关 + 中间乱序 + 救援关；
     - `of` (`official`) / `doof` (`disorderofficial`)：全官方地图（含 C9 / C13 / C14）顺序 / 乱序随机；
     - `uof` (`unofficial`) / `douof` (`disorderunofficial`)：热门三方对抗图顺序 / 乱序随机。
   - 支持通过 `l4d2mm_max_maps_num`（默认 `2`）限制同一部战役最多入选几张章节，并支持终局救援离开后自动开启下一轮随机连打。
2. **跨战役总分继承与特殊双章战役（C6/C7、C9/C14）无缝桥接**：
   - 专门处理 `c6m2_bedlam`、`c9m2_lots` 等双章战役结束时的分数提取与强制跨战役切图，通过 `CTerrorGameRules::SetCampaignScores` 与 `L4D2Direct_SetVSCampaignScore` 恢复两队累积比分并在落后时自动调用 `L4D2_SwapTeams()` 平衡先后手。
3. **Anne 关键修复与多模式兼容**：
   - **修复 `sm_nextmap` 残留污染**：彻底清理旧版写入 `''` 导致 SourceMod 换图后异常回填旧地图名的问题，换图启动与插件卸载时均安全复位 `sm_nextmap`。
   - **原生兼容 `coop` / `realism` / `versus` / `versus_coop_mode`**：在标准对抗下于下半场结束（`L4D2_OnEndVersusModeRound_Post`）推进下一张混合图；在合作战役或加载了 [`ANNE-GP-33` (`versus_coop_mode`)](../versus_coop_mode/README.md) 的单回合内鬼对抗模式下自动改由 `map_transition`（经 `VersusCoopMode_IsMapTransitioning()` 校验）与 `finale_vehicle_leaving` 推进赛程。

---

## 四、安装步骤

1. 确保服务器已安装 `builtinvotes` 与 `left4dhooks`。
2. 下载 [`ANNE-GP-35-mixmap.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-35-mixmap.zip)，解压覆盖至服务端 `left4dead2/` 目录（自动就位 `addons/sourcemod/plugins/l4d2_mixmap.smx`、全语种翻译以及 `left4dead2/cfg/mixmap/*.cfg` 与 `mapnames.txt`）。
3. 重启服务器或执行 `sm plugins load l4d2_mixmap`，玩家在游戏内输入 `!mixmap` 即可发起投票。

---

## 五、指令、参数与转发接口（Commands, ConVars & Forwards）

### 1. 玩家、管理员与配置指令

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `!mixmap [预设名/缩写]` (`sm_mixmap`) | 场内玩家（非旁观） | 发起内置投票开启随机混合地图组；不带参数默认 `default`，支持缩写 `do` / `of` / `doof` / `uof` / `douof` 或 `cfg/mixmap/` 下任意自定义 `.cfg` 名 |
| `!stopmixmap` (`sm_stopmixmap`) | 场内玩家（非旁观） | 发起内置投票中止当前混合地图赛程 |
| `!maplist` (`sm_maplist`) | 全体玩家 | 在聊天栏查看本轮抽取的完整地图顺序与当前所处关卡进度（保密模式下未打关卡显示为“保密”） |
| `sm_fmixmap [预设名/缩写]` | `ADMFLAG_ROOT` | 管理员/控制台免投票强制开启指定预设池的随机混合赛程 |
| `sm_manualmixmap <图1> <图2> ...` | `ADMFLAG_ROOT` | 管理员按指定地图代码顺序手动编排一轮混合赛程 |
| `sm_fstopmixmap` | `ADMFLAG_ROOT` | 管理员免投票强制中止当前混合地图赛程并清空状态 |
| `sm_allmap` / `sm_allmaps` | `ADMFLAG_ROOT` | 在聊天栏打印全部官方战役各章节地图代码速查表 |
| `sm_addmap <地图名> <标签1> [标签2...]` | *(服务端 cfg 专用)* | 在 `cfg/mixmap/*.cfg` 中将地图注册到指定抽签标签池 |
| `sm_tagrank <标签> <顺位0..N>` | *(服务端 cfg 专用)* | 在 `cfg/mixmap/*.cfg` 中指定第 `0..N` 关从哪个标签池抽取 |

### 2. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2mm_nextmap_print` | `1` | 是否公开显示后续抽取到的地图名称（`1` = `!maplist` 与过关时公开预告下一张图；`0` = 未打关卡显示为“保密”盲盒模式） |
| `l4d2mm_max_maps_num` | `2` | 同一轮抽签中允许来自同一部战役的最大章节数（`0` = 不限制，`1 ~ 5` = 超出自动重抽） |
| `l4d2mm_finale_end_start` | `1` | 最后一关救援载具离开后是否自动按原预设重新抽取并开启下一轮 Mixmap（`1` 自动续抽，`0` 结束后停止） |

### 3. 对外 Global Forwards

- `forward void OnCMTStart(int mapCount, const char[] firstMap);` — 混合地图组抽签完成、即将切入第一张地图前触发。
- `forward void OnCMTNextKnown(const char[] nextMap);` — 每关加载完成后触发，提前告知其他插件下一顺位地图名。
- `forward void OnCMTEnd();` — 整轮混合赛程最后一张地图完成时触发。
