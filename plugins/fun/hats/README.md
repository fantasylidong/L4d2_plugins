# [ANNE-FUN-02] 玩家头顶装饰帽子系统 (`hats`)

> **一句话定位**：使用 L4D2 原版内置模型为玩家头顶挂载近百种趣味装饰帽子（无需客户端下载任何第三方模型），自动处理第一/第三人称视角显隐切换、防隔墙透视发光，并支持与积分/RPG 系统软联动。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-02` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/hats`） |
| **当前版本** | `1.47.0` |
| **作者 / 来源** | SilverShot · 东（Anne 多语言、数据库偏好与积分软联动适配） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **必需依赖** | SourceMod 内置 `clientprefs` |
| **可选联动** | `ANNE-STA-01` (`l4d_stats`) · `ANNE-STA-03` (`anne_rpg`) · `ThirdPersonShoulder_Detect`（均已 `#undef REQUIRE_PLUGIN` 软绑定，独立安装即可运行） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + `data/l4d_hats.cfg` 模型清单 + 全语种帽子名翻译 + `.inc`，解压至 `left4dead2/` 即可） | [`ANNE-FUN-02-hats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-02-hats.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`l4d_hats.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/hats/l4d_hats.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d_hats.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/hats/l4d_hats.sp) |
| **帽子模型配置 (`l4d_hats.cfg` Raw)** | 放入 `addons/sourcemod/data/l4d_hats.cfg` | [`l4d_hats.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/data/l4d_hats.cfg) |
| **公共头文件 (`l4d_hats.inc` Raw)** | 供商店/RPG 等外部插件控制玩家帽子 | [`l4d_hats.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/l4d_hats.inc) |

---

## 三、核心特性与解耦说明

- **零客户端下载负担**：默认 `l4d_hats.cfg` 精选游戏原版道具模型（侏儒、警灯、电锯圆盘、吉他、路障等），普通玩家直连进服即可正常看到所有帽子。
- **智能视角防挡视线**：第一人称作战时自动对本人隐藏头顶模型避免遮挡准星；切换第三人称（`c_thirdpersonshoulder`）、挂边、倒地或被特感控制时自动显示。
- **独立或联动双模式**：
  - **独立运行**：将 `l4d_hats_menu` 与 `l4d_hats_make` 设为空串 `""` 即可开放全服玩家自由选戴，并通过 `l4d_hats_save 1` 用本地 `clientprefs` SQLite 保存个人帽子偏好。
  - **RPG 商城联动**：默认 `l4d_hats_menu "f"` 可交由 `anne_rpg` 积分商城控制解锁与跨服 MySQL 持久化。

---

## 四、安装步骤

1. 下载 [`ANNE-FUN-02-hats.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-02-hats.zip)，解压覆盖到服务端 `left4dead2/` 目录。
2. 若希望所有普通玩家无需积分商城也能直接输入 `!hats` 选帽子，请在 `cfg/sourcemod/l4d_hats.cfg` 中将 `l4d_hats_menu ""` 与 `l4d_hats_make ""` 置空，并设 `l4d_hats_save "1"`。

---

## 五、常用指令与参数（Commands & ConVars）

### 1. 常用指令

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `!hats` / `!hat` | 由 `l4d_hats_menu` 控制 | 打开帽子选择菜单，或指定帽子名称/编号佩戴 |
| `!hatoff` | 玩家 | 摘下当前佩戴的帽子 |
| `!hatshow` / `!hatview` | 玩家 | 切换是否在第三人称视角显示自己的帽子 |
| `!hatc` / `!hatoffc` / `!hatrandom` | 管理员 (`z`) | 为指定玩家更换、摘除或随机分配全服帽子 |
| `!hatadd` / `!hatdel` / `!hatpos` / `!hatang` / `!hatsize` / `!hatsave` | 管理员 (`z`) | 在线微调帽子坐标偏移、角度、缩放并保存至 `data/l4d_hats.cfg` |

### 2. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d_hats_allow` | `1` | 插件总开关（`1`=开启，`0`=关闭） |
| `l4d_hats_menu` | `"f"` | 打开 `!hats` 菜单所需管理员标志（设 `""` 允许所有玩家自由打开） |
| `l4d_hats_make` | `"f"` | 允许佩戴/出生戴帽的权限标志（设 `""` 允许所有玩家） |
| `l4d_hats_save` | `0` | 是否用 `clientprefs` 记住玩家上次选择的帽子（独立运行时建议设 `1`） |
| `l4d_hats_bots` | `0` | 是否允许 AI 生还者 Bot 出生携带帽子（`0`=否，`1`=是） |
| `l4d_hats_random` | `0` | 开局自动戴随机帽（`0`=关闭，`1`=每回合随机，`2`=仅首次进服随机） |
| `l4d_hats_change` | `1.3` | 选帽子后自动切入第三人称预览的持续秒数（`0`=不预览） |
| `l4d_hats_third` | `1` | 玩家处于第三人称时自动显示本人帽子、切回第一人称自动隐藏 |
| `l4d_hats_wall` | `1` | 隔墙时隐藏帽子轮廓防发光穿墙暴露位置（`1`=开启，`0`=关闭） |
| `l4d_hats_opaque` | `255` | 帽子不透明度（`0` 全透明 ~ `255` 完全不透明） |
