# [ANNE-FUN-03] 治疗侏儒回血玩具 (`healing_gnome`)

> **一句话定位**：将《黑色狂欢节》的花园侏儒玩偶变成可携带的移动医疗站——手持侏儒可持续恢复实血或虚血（可选回满时清除黑白状态，或开启范围治疗波纹光环）。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **插件编号** | `ANNE-FUN-03` |
| **所属分类** | 趣味娱乐与外观特效（`plugins/fun/healing_gnome`） |
| **当前版本** | `1.16` |
| **作者 / 来源** | SilverShot · 东（多语言翻译与多特服参数适配） |
| **编译平台** | 跨平台（`Linux / Windows` SMX 字节码 \| `spcomp64 1.12.0.7263` \| `SourceMod >= 1.12`） |
| **外部依赖** | 无额外扩展依赖（仅使用 SourceMod 官方内置 `sdktools`） |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载直链 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | **推荐**（含 `.smx` + 中英日韩等多语种 `gnome.phrases.txt`，解压至 `left4dead2/` 即可） | [`ANNE-FUN-03-healing_gnome.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-03-healing_gnome.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件更新（放入 `addons/sourcemod/plugins/`） | [`gnome.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/healing_gnome/gnome.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`gnome.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/fun/healing_gnome/gnome.sp) |

---

## 三、核心功能说明

- **手持回血**：玩家抱起侏儒（`weapon_gnome`）期间按固定周期恢复实血或临时虚血，可独立设置实血/虚血恢复上限。
- **回满清除黑白（可选）**：开启 `l4d2_gnome_full` 后，当生命值恢复到上限时可自动重置倒地次数并消除黑白屏濒死状态。
- **范围治疗力场（可选）**：开启 `l4d2_gnome_healing_field 1` 后，侏儒可向周围一定半径内的队友周期性散发绿色治疗光圈并群体回血。
- **灵活刷出方式**：支持每关安全屋自动生成、开局随机发给一名生还者、或由管理员按地图自定义保存固定刷点。

---

## 四、安装步骤

1. 下载 [`ANNE-FUN-03-healing_gnome.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-FUN-03-healing_gnome.zip)，解压覆盖至服务端 `left4dead2/` 目录。
2. 首次启动会自动生成 `cfg/sourcemod/l4d2_gnome.cfg`，按服务器难度调整 `l4d2_gnome_safe`（如设为 `1` 让安全屋每关刷出一只侏儒）。

---

## 五、指令与参数（Commands & ConVars）

### 1. 管理员指令（需 `ADMFLAG_ROOT` `z` 权限）

| 指令 | 说明 |
| --- | --- |
| `!gnome` | 在准星位置临时生成一只治疗侏儒 |
| `!gnomesave` | 在准星位置生成侏儒并将该刷点保存到当前地图配置中 |
| `!gnomedel` / `!gnomekill` | 删除准星指向的固定刷点 / 清除本图全部固定刷点 |
| `!gnomelist` / `!gnometele` | 列出当前地图所有侏儒坐标 / 传送到指定编号的侏儒处 |
| `!gnomepos` / `!gnomeang` | 微调地图侏儒刷点的坐标与朝向 |

### 2. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_gnome_allow` | `1` | 插件总开关（`1`=启用，`0`=关闭） |
| `l4d2_gnome_safe` | `0` | 开局自动刷出侏儒（`0`=不自动刷，`1`=刷在起点安全屋，`2`=随机塞给一名玩家） |
| `l4d2_gnome_heal` | `1` | 是否启用手持侏儒单人回血（`1`=开启，`0`=关闭） |
| `l4d2_gnome_temp` | `-1` | 每次回血类型与数值（`-1`=按临时虚血回，正数=每次恢复实血量） |
| `l4d2_gnome_max_main` | `100` | 手持侏儒可恢复到的最大实血上限 |
| `l4d2_gnome_max_temp` | `100.0` | 手持侏儒可恢复到的最大临时血量上限 |
| `l4d2_gnome_full` | `0` | 回至满血上限时是否清除黑白濒死状态（`0`=否，`1`=虚血满时清除，`2`=实血满时清除） |
| `l4d2_gnome_glow` | `200` | 侏儒轮廓高亮显示距离（`0`=关闭发光） |
| `l4d2_gnome_glow_color` | `"255 0 0"` | 侏儒轮廓发光 RGB 颜色 |
| `l4d2_gnome_healing_field` | `0` | 是否开启群体范围治疗光环（`1`=开启，`0`=关闭） |
| `l4d2_gnome_healing_field_end_radius` | `350.0` | 范围治疗光环覆盖半径 |
