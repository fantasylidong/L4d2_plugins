# [EXT-06] Actions NextBot 行为树定制补丁版拓展 (`actions`)

> **一句话定位**：基于 BHaType `Actions` 扩展 `3.7.6` 深度修复与增强的 **`3.7.6-anne.2` 定制补丁版**——开启 SourcePawn 自定义 NextBot Behavior Action 构造器，并根治原版在特感频繁刷死、插件卸载和嵌套迁移时的内存残留、重复 `delete` 与链表迭代器失效炸服崩溃。

---

## 一、元数据与编译信息

| 属性 | 详情 |
| --- | --- |
| **拓展编号** | `EXT-06` |
| **所属分类** | 通用独立与定制 C++ 拓展（`extensions/actions`） |
| **当前版本** | `3.7.6-anne.2`（上游基准：BHaType `Actions 3.7.6`） |
| **作者 / 来源** | BHaType（原作者） · 东 (`actions-3.7.6-anne.2.patch` 定制补丁) |
| **编译平台** | **双端原生 32-bit x86**<br>• **Linux (强烈推荐生产服必用定制版)**: `actions.ext.2.l4d2.so` (`3.7.6-anne.2` 补丁版，Clang x86 `-static-libgcc -static-libstdc++ -Wl,--build-id=sha1`)<br>• **Windows**: `actions.ext.2.l4d2.dll`（随包附带 Windows x86 兼容版；如需自定义构造器可按下方补丁在 MSVC 重编）<br>• 运行时 ABI: `Metamod:Source >= 1.12` + `SourceMod >= 1.12` (`hl2sdk-l4d2`) |
| **配套文件** | `actions.autoload` · [`gamedata/actions.games.txt`](../../gamedata/actions.games.txt) · [`include/actions*.inc`](../../include/actions.inc) · [`actions-3.7.6-anne.2.patch`](actions-3.7.6-anne.2.patch) |

---

## 二、直接下载

| 下载项 | 适用平台 / 场景 | 下载直链 |
| --- | --- | --- |
| **双端开箱即用完整包 (`.zip`)** | 含 `.so` + `.dll` + `.autoload` + `actions.games.txt` + 3 个 `.inc` + `.patch` 补丁，解压至 `left4dead2/` 即可 | [`EXT-06-actions.zip`](https://github.com/fantasylidong/L4d2_plugins/releases/latest/download/EXT-06-actions.zip) |
| **Linux 定制版二进制 (`.so` Raw)** | **Linux 生产服必装** (`addons/sourcemod/extensions/actions.ext.2.l4d2.so`) | [`actions.ext.2.l4d2.so`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/actions/bin/actions.ext.2.l4d2.so) |
| **Windows 拓展二进制 (`.dll` Raw)** | Windows SRCDS (`addons/sourcemod/extensions/actions.ext.2.l4d2.dll`) | [`actions.ext.2.l4d2.dll`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/actions/bin/actions.ext.2.l4d2.dll) |
| **自动加载声明 (`.autoload` Raw)** | 放入 `addons/sourcemod/extensions/` 随服自启 | [`actions.autoload`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/actions/actions.autoload) |
| **配套 GameData (`.txt` Raw)** | **必装**，放入 `addons/sourcemod/gamedata/` | [`actions.games.txt`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/gamedata/actions.games.txt) |
| **SourcePawn 头文件 (`.inc` Raw)** | 放入 `addons/sourcemod/scripting/include/` | [`actions.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/actions.inc) · [`actions_constructor.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/actions_constructor.inc) · [`actions_processors.inc`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/include/actions_processors.inc) |
| **定制 C++ 补丁 (`.patch` Raw)** | 对上游 `Actions 3.7.6` 源码的完整 Diff 补丁 | [`actions-3.7.6-anne.2.patch`](https://raw.githubusercontent.com/fantasylidong/L4d2_plugins/main/extensions/actions/actions-3.7.6-anne.2.patch) |

---

## 三、相对上游 `3.7.6` 的 6 项核心修复与增强

1. **开启自定义 Behavior Action 构造器 (`INCLUDE_ACTIONS_CONSTRUCTOR`)**：在 `AMBuilder` 中显式启用构造器支持，使 Actions 3.0 特感插件（如 `ANNE-AI-03` `ai_tank3` 主动打铁状态机 `AnneTankHitProp`、`ANNE-AI-04` `ai_charger3` 等）能够在 SourcePawn 中动态创建与挂接自定义 NextBot 状态机节点。
2. **修复 Action 销毁后的悬垂映射与内存累积 (`ClearUserData`)**：将仅 `clear()` 容器改为同步 `erase(action)` 清理 `m_actionsUserData`、`m_actionsIndentityUserData` 与 `m_actionActor`，彻底杜绝长时运行服旧 Action 地址复用命中脏归属数据。
3. **修复 `ProcessInitialContainedAction` 与无效状态迁移导致的重复释放 (`double free`)**：新增 `IsTrackedAction()` 校验，在 `Deallocate`、初始子状态装填与状态切换覆盖前统一 `RemovePending()`，仅在 `CHANGE_TO` / `SUSPEND_FOR` 时写入 `AddPending()` 并对 `nullptr` 做保护。
4. **修复嵌套回调重入与运行期移除监听者的迭代器失效崩溃**：将单布尔值 `m_isInExecution` 升级为可重入深度计数 `m_executionDepth`，采用延迟标记回收（待最外层 `m_executionDepth == 0` 时统一 `ProcessDeletors()` / `PruneEmptyListeners()`），彻底解决热卸载 AI 插件或嵌套销毁 Action 时的 `SIGSEGV` 炸服。
5. **Linux Clang 现代工具链兼容**：将 Windows 专有 `strcpy_s` 替换为 `ke::SafeStrcpy`，并静态链接 `-static-libstdc++`。
6. **注入 ELF SHA-1 Build-ID**：添加 `-Wl,--build-id=sha1`，便于 `Accelerator` 崩溃分析精确匹配符号表。

---

## 四、依赖此拓展的插件与安装注意事项

- **强依赖插件清单**：
  - 独立修复/玩法插件：`FIX-09` `l4d_fix_common_shove`、`GP-11` `witch_pursuit_manager` 等（单独安装 `EXT-06-actions.zip` 即可）。
  - Anne 特感 AI 3.0 协同体系：`ANNE-AI-03..09`（`ai_tank3`、`ai_charger3`、`ai_boomer3`、`ai_spitter3`、`ai_smoker3`、`ai_hunter2`、`ai_jockey2`，整套包 `ANNE-AI-SUITE-ALL.zip` 已自动内置本拓展）。
- ⚠️ **Linux 生产服严禁回退原版 `3.7.6`**：回退未打补丁的上游 `actions.ext.2.l4d2.so` 会导致上述使用 `ActionsConstructor` 的 AI 3.0 插件因缺少 Native 无法加载，且高特感密度下易触发重入崩溃。
- **安装与核验**：解压 `EXT-06-actions.zip` 至 `left4dead2/` 目录后**重启 SRCDS 进程**，执行 `sm exts list` 确认显示 `Actions (3.7.6-anne.2) by BHaType: Nextbot action tree manager`。

### 从上游源码应用补丁自编译步骤

```bash
git clone https://github.com/ProjectSky/sm-ext-actions.git actions
cd actions && git apply /path/to/actions-3.7.6-anne.2.patch
# 放入 SourceMod 1.12 extensions/ 目录后通过 AMBuild (--sdks=l4d2 --targets=x86) 构建即可
```
