# [ANNE-GP-34] 地图 Nav 导航网格变体按需重定向加载器 (`nav_variant_loader`)

> **一句话定位**：通过 `DHooks` 拦截引擎底层 `IBaseFileSystem::ReadFile` 并在切换配置时主动释放 `CNavMesh::ReleaseCachedNavData` 缓存，按当前 Stripper 路径与模式配置把官方地图 `.nav` 无缝重定向至定制导航网格变体（**仅支持 Linux 服务端**）。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **编号** | `ANNE-GP-34` |
| **所属分类** | 游戏机制与战斗平衡（`plugins/gameplay/nav_variant_loader`） |
| **当前版本** | `0.2` |
| **作者 / 来源** | morzlee（东）· 原创自研 |
| **编译平台** | **仅 Linux (`Linux x86 SRCDS`)**<br>`依赖 Linux server_srv.so 符号签名与虚表偏移 \| spcomp64 1.12.0.7263 \| SourceMod >= 1.12` |
| **必需依赖** | `dhooks`、配套 `gamedata/l4d2_nav_variant.txt`（仅 Linux）、映射配置 `configs/nav_variants.cfg` |
| **可选联动** | `Stripper:Source`（自动监听 `stripper_cfg_path` 匹配守卫）· `readyup`（可选监听 `l4d_ready_cfg_name` 配置名守卫）· [`ANNE-EXT-03` (`anne_spawn_accel`)](../../../extensions/anne_spawn_accel/README.md) |

---

## 二、直接下载

| 下载项 | 适用场景 | 下载链接 |
| --- | --- | --- |
| **开箱即用完整包 (`.zip`)** | 首次安装（含 `.smx`、Linux `l4d2_nav_variant.txt` 与默认 `nav_variants.cfg`，解压至 `left4dead2/` 即可） | [`ANNE-GP-34-nav_variant_loader.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-34-nav_variant_loader.zip) |
| **预编译插件 (`.smx` Raw)** | 单文件快速替换更新（放入 `addons/sourcemod/plugins/`） | [`l4d2_nav_variant.smx`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/nav_variant_loader/l4d2_nav_variant.smx) |
| **插件源码 (`.sp` Raw)** | 审阅或二次开发 | [`l4d2_nav_variant.sp`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/plugins/gameplay/nav_variant_loader/l4d2_nav_variant.sp) |
| **GameData 签名 (`.txt` Raw)** | 放入 `addons/sourcemod/gamedata/`（**仅 Linux `@filesystem` / `@TheNavMesh` / `ReleaseCachedNavData`**） | [`l4d2_nav_variant.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/l4d2_nav_variant.txt) |
| **变体映射配置 (`.cfg` Raw)** | 放入 `addons/sourcemod/configs/`（定义地图名 → 变体名 → `maps/.../*.nav` 路径） | [`nav_variants.cfg`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/configs/sourcemod/nav_variants.cfg) |

---

## 三、核心原理与解决痛点

1. **同一服务端无污染共存多套地图几何与 `.nav`**：
   - 当一台服务器同时承载标准竞技对抗（如 `zonemod`）与自定义扩建/爬梯增补模式（如 `zonemod_anne` Stripper 改图）时，直接覆盖 `left4dead2/maps/cXmY.nav` 会破坏原版或其他模式的特感寻路与客户端校验。
   - 本插件在 `IBaseFileSystem::ReadFile` 底层读取 `maps/<map>.nav`（`pathID == "GAME"`）时按需将路径改写为 `maps/anne_nav/<map>.nav` 等独立子目录文件，原版 `.nav` 完好保留。
2. **自动驱逐引擎 Nav 二进制缓存（`CNavMesh::ReleaseCachedNavData`）**：
   - L4D2 引擎在首次加载某张图的 `.nav` 后会缓存其二进制数据，导致中途切换模式配置后重新载图可能继续复用旧缓存而使替换失效。
   - 本插件监听 `l4d2_nav_variant_*`、`stripper_cfg_path` 与 `l4d_ready_cfg_name` 变更，一旦激活状态变化即在下一帧自动通过 `SDKCall` 调用 `CNavMesh::ReleaseCachedNavData(TheNavMesh)` 清空引擎缓存，确保下一次载图 100% 读取新变体。
3. **严格路径安全校验与自动回退**：
   - 仅允许重定向至 `maps/` 开头、以 `.nav` 结尾且不含 `..` 的安全相对路径；若目标变体文件在服务端磁盘上不存在，自动记录告警并无缝回退读取地图默认 `.nav`，绝不导致卡图崩溃。
4. **⚠️ Linux 专属平台说明**：
   - `gamedata/l4d2_nav_variant.txt` 依赖 Linux `server_srv.so` 导出符号 `@filesystem`、`@TheNavMesh`、`@_ZN8CNavMesh20ReleaseCachedNavDataEv` 及 `IBaseFileSystem::ReadFile` Linux 虚表偏移 `14`，**仅支持 Linux 服务端**。

---

## 四、安装步骤

1. 下载 [`ANNE-GP-34-nav_variant_loader.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/ANNE-GP-34-nav_variant_loader.zip)，解压至 Linux 服务端 `left4dead2/` 目录。
2. 将定制的变体 `.nav` 文件放置于 `left4dead2/maps/anne_nav/`（或在 `addons/sourcemod/configs/nav_variants.cfg` 中自定义的 `maps/<subdir>/` 路径）。
3. 根据你的 Stripper 目录设置 `l4d2_nav_variant_stripper_path`（默认匹配 `cfg/stripper/zonemod_anne`；若无需绑定特定 Stripper 目录可将其设为空字符串 `""`），切图后可通过 `sm_nav_variant_status` 验证 `current_file_read_success=1`。

---

## 五、参数与指令（ConVars & Commands）

### 1. 核心 ConVars

| ConVar | 默认值 | 说明 |
| --- | --- | --- |
| `l4d2_nav_variant_enable` | `1` | 是否启用 `.nav` 导航网格变体重定向（`1` 开启，`0` 关闭使用原图默认 `.nav`） |
| `l4d2_nav_variant_name` | `anne` | 当前激活的导航变体键名（对应 `nav_variants.cfg` 中地图节点下的子键名；设为空则使用原图默认 `.nav`） |
| `l4d2_nav_variant_config` | `configs/nav_variants.cfg` | 相对于 `addons/sourcemod/` 的 KeyValues 变体映射配置文件路径 |
| `l4d2_nav_variant_stripper_path` | `cfg/stripper/zonemod_anne` | 仅当 `stripper_cfg_path` 等于该路径时才激活变体重定向（设为空字符串 `""` 则禁用此守卫条件） |
| `l4d2_nav_variant_required_cfg` | `""` | 可选的 `l4d_ready_cfg_name` 子串匹配守卫（非空时仅当 ReadyUp 配置名包含该子串才激活；为空则忽略） |
| `l4d2_nav_variant_debug` | `0` | 是否向服务器日志输出详细的 `.nav` 重定向决策与缓存清理调试信息（`0` 关闭，`1` 开启） |
| `l4d2_nav_variant_version` | `0.2` | 插件版本标识 ConVar（`FCVAR_DONTRECORD`） |

### 2. 管理员诊断指令

| 指令 | 权限 | 说明 |
| --- | --- | --- |
| `sm_nav_variant_status` | `ADMFLAG_ROOT` | 打印当前激活状态、Stripper 匹配情况、当前地图映射路径及最近一次底层文件读取成功与否的完整诊断报告 |
| `sm_nav_variant_reload` | `ADMFLAG_ROOT` | 热重载 `nav_variants.cfg` 并自动排队清空引擎 Nav 缓存 |
| `sm_nav_variant_clearcache` | `ADMFLAG_ROOT` | 手动调用 `CNavMesh::ReleaseCachedNavData` 强制清空下一次载图的 Nav 缓存 |
