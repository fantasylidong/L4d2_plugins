#!/usr/bin/env python3
"""
Generate or verify the root Chinese README.md master catalog organized around the
Two-Direction Architecture:
  1) Universal Standalone Modules (extensions/* + plugins/{gameplay,server,stats-rpg,fixes,fun}/*)
  2) Anne Special Infected AI & Spawning Tightly-Coupled Suite (anne-ai/{extensions,plugins}/*)
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
GITHUB_REPO = "fantasylidong/L4d2_plugins"
RAW_BASE = f"https://raw.githubusercontent.com/{GITHUB_REPO}/main"
RELEASE_BASE = f"https://github.com/{GITHUB_REPO}/releases/latest/download"

STANDALONE_SECTIONS: list[tuple[str, str, str, str, Path]] = [
    ("extensions", "EXT", "1.1 通用原生与定制 C++ 拓展（`EXT` · `extensions/`）", "拓展", REPO_ROOT / "extensions"),
    ("gameplay", "GP", "1.2 游戏机制、导演刷特与战斗平衡（`GP` · `plugins/gameplay/`）", "插件", REPO_ROOT / "plugins" / "gameplay"),
    ("server", "SRV", "1.3 服管运营与竞技对抗（`SRV` · `plugins/server/`）", "插件", REPO_ROOT / "plugins" / "server"),
    ("stats-rpg", "STA", "1.4 积分统计、RPG 商店与称号 HUD（`STA` · `plugins/stats-rpg/`）", "插件", REPO_ROOT / "plugins" / "stats-rpg"),
    ("fixes", "FIX", "1.5 漏洞修复与稳定防护（`FIX` · `plugins/fixes/`）", "插件", REPO_ROOT / "plugins" / "fixes"),
    ("fun", "FUN", "1.6 趣味娱乐与外观特效（`FUN` · `plugins/fun/`）", "插件", REPO_ROOT / "plugins" / "fun"),
]

ANNE_AI_SECTIONS: list[tuple[str, str, str, str, Path]] = [
    ("anne-ext", "ANNE-EXT", "2.1 Anne AI 专用原生 C++ 协同拓展（`ANNE-EXT` · `anne-ai/extensions/`）", "拓展", REPO_ROOT / "anne-ai" / "extensions"),
    ("anne-ai", "ANNE-AI", "2.2 Anne 3.0 特感 AI 状态机与有向路网刷特套件（`ANNE-AI` · `anne-ai/plugins/`）", "插件", REPO_ROOT / "anne-ai" / "plugins"),
]

PLATFORM_LABELS: dict[str, str] = {
    "smx-cross-platform": "跨平台 (`Linux / Windows`)<br>`spcomp64 1.12.0.7263`",
    "smx-cross-platform-gamedata": "跨平台 (`Linux / Windows` 含双端签名)<br>`spcomp64 1.12.0.7263`",
    "smx-linux-only": "仅 Linux (`Linux x86 SRCDS`)<br>`spcomp64 1.12.0.7263`",
    "native-ext-dual-x86": "双端原生 (`Linux x86 .so` + `Win x86 .dll`)<br>`MM:S 1.12 / SM 1.12 API v8`",
    "native-ext-linux-x86": "Linux 原生 (`Linux x86 .so`)<br>`MM:S 1.12 / SM 1.12 API v8`",
}


def load_section_items(base: Path) -> list[dict[str, Any]]:
    items: list[dict[str, Any]] = []
    if not base.is_dir():
        return items

    for child in sorted(base.iterdir()):
        meta_file = child / "meta.json"
        if child.is_dir() and meta_file.is_file():
            meta = json.loads(meta_file.read_text(encoding="utf-8"))
            meta["_rel_dir"] = child.relative_to(REPO_ROOT).as_posix()
            items.append(meta)

    def sort_key(m: dict[str, Any]) -> tuple[int, str]:
        item_id = str(m.get("id", ""))
        tail = item_id.rsplit("-", 1)[-1]
        return (int(tail) if tail.isdigit() else 9999, str(m.get("slug", "")))

    return sorted(items, key=sort_key)


def escape_cell(text: str) -> str:
    return text.replace("|", "\\|").replace("\n", " ").strip()


def format_deps(meta: dict[str, Any]) -> str:
    parts: list[str] = []
    req = meta.get("required_extensions") or []
    opt = meta.get("optional_extensions") or []
    gds = meta.get("gamedata") or []
    if req:
        parts.append("必需: " + ", ".join(f"`{x}`" for x in req))
    if opt:
        parts.append("可选: " + ", ".join(f"`{x}`" for x in opt))
    if gds and not req:
        parts.append("含 GameData")
    return "<br>".join(parts) if parts else "无额外扩展依赖"


def format_downloads(meta: dict[str, Any]) -> str:
    item_id = meta["id"]
    slug = meta["slug"]
    rel_dir = meta["_rel_dir"]
    links = [f"[📦 完整包 `.zip`]({RELEASE_BASE}/{item_id}-{slug}.zip)"]

    if meta.get("type") == "extension":
        bins = meta.get("binaries") or {}
        if bins.get("linux"):
            links.append(f"[🐧 `.so`]({RAW_BASE}/{rel_dir}/{bins['linux']})")
        if bins.get("windows"):
            links.append(f"[🪟 `.dll`]({RAW_BASE}/{rel_dir}/{bins['windows']})")
    else:
        entries = meta.get("entries") or []
        if len(entries) == 1:
            smx_rel = entries[0]["smx"]
            links.append(f"[⚡ `.smx`]({RAW_BASE}/{rel_dir}/{smx_rel})")
        elif len(entries) > 1:
            for ent in entries:
                smx_rel = ent["smx"]
                smx_name = Path(smx_rel).name
                links.append(f"[⚡ `{smx_name}`]({RAW_BASE}/{rel_dir}/{smx_rel})")

    return " · ".join(links)


def render_section_tables(
    sections: list[tuple[str, str, str, str, Path]],
    all_by_cat: dict[str, list[dict[str, Any]]],
    lines: list[str],
) -> None:
    for cat, _prefix, heading, kind_cn, _base in sections:
        items = all_by_cat[cat]
        lines.append(f"### {heading}")
        lines.append("")
        lines.append(f"| 编号 | {kind_cn}名称与文档 | 版本 | 核心功能简介 | 编译平台 | 依赖 / 配套 | 直接下载 |")
        lines.append("| --- | --- | --- | --- | --- | --- | --- |")

        if not items:
            lines.append("| `-` | *(暂无条目)* | `-` | 待模块迁入后自动生成 | `-` | `-` | `-` |")
        else:
            for meta in items:
                item_id = meta["id"]
                slug = meta["slug"]
                name_cn = escape_cell(meta["name_cn"])
                rel_dir = meta["_rel_dir"]
                ver = escape_cell(str(meta["version"]))
                summary = escape_cell(meta["summary"])
                plat = PLATFORM_LABELS.get(meta["platform"], escape_cell(meta["platform"]))
                deps = format_deps(meta)
                dls = format_downloads(meta)
                lines.append(
                    f"| `{item_id}` | [**{name_cn}**]({rel_dir}/README.md)<br>`{slug}` | `{ver}` | {summary} | {plat} | {deps} | {dls} |"
                )
        lines.append("")


def render_readme() -> str:
    all_sections = STANDALONE_SECTIONS + ANNE_AI_SECTIONS
    all_by_cat = {cat: load_section_items(base) for cat, _, _, _, base in all_sections}

    st_ext_count = len(all_by_cat["extensions"])
    st_plugin_count = sum(len(all_by_cat[cat]) for cat, _, _, _, _ in STANDALONE_SECTIONS if cat != "extensions")
    anne_ext_count = len(all_by_cat["anne-ext"])
    anne_plugin_count = len(all_by_cat["anne-ai"])

    total_ext = st_ext_count + anne_ext_count
    total_plugins = st_plugin_count + anne_plugin_count

    lines: list[str] = [
        "# L4D2 插件与原生拓展仓库 (L4d2_plugins)",
        "",
        "本仓库整理并持续维护个人自研及深度定制改版的 **Left 4 Dead 2 SourceMod 原生 C++ 拓展（Extensions）与模块化 SourcePawn 插件（Plugins）**。为兼顾普通服务器**单装即用、零心智负担**与高强度药役服务器**底层 C++ 路网/状态机深度咬合**的差异化诉求，全仓清晰划分为 **两大方向**：",
        "",
        f"- **当前收录总计**：**{total_ext} 个原生/定制 C++ 拓展**（{st_ext_count} 个通用独立拓展 + {anne_ext_count} 个 Anne AI 专用拓展）与 **{total_plugins} 个 SourcePawn 插件**（{st_plugin_count} 个通用独立插件 + {anne_plugin_count} 个 Anne AI 强协同套件插件）。",
        "- 所有项目均分配固定编号、由 **`SourcePawn Compiler 1.12.0.7263`** 统一重编译，并提供 **GitHub Raw 单文件即时直链** 与 **GitHub Releases 开箱即用 `.zip` 完整包直链**。",
        "",
        "---",
        "",
        "## 一、两大方向架构选型指南",
        "",
        "| 维度 | 方向一：通用独立模块（`extensions/` + `plugins/`） | 方向二：Anne 特感 AI 增强与刷特强协同体系（`anne-ai/`） |",
        "| --- | --- | --- |",
        "| **设计目标** | **单装即用、彻底解耦、按需自由选配** | **C++ 底层路网/寻路快照与 3.0 状态机深度咬合，推荐整套部署** |",
        "| **适用场景** | 各类战役、写实、绝境、ZoneMod 对抗、RPG 积分服及虚拟主机/轻量租用服 | 追求极致特感协同压迫感、精准有向 Nav 找点与零卡顿高特药役/多特战役服 |",
        "| **扩展依赖** | 各 C++ 拓展按单一职责拆分（引擎防崩、进服分包、推救补偿、可靠单播音效、Bot 性能守卫、贴花免 Edict 防炸服），插件零私有扩展强绑 | 由 `ANNE-EXT-01 (anne_spawn_accel)` + `ANNE-EXT-02 (anne_nextbot)` + `EXT-06 (actions)` 三大 C++ 扩展驱动上层 `ANNE-AI-01..19` |",
        "| **刷特与 AI 建议** | 轻量服无需安装任何自定义 C++ 扩展即可选用 `GP-21 (dirspawn)` + `GP-22 (hardsi_core_2)` 获得多特体验 | 直接下载 **`ANNE-AI-SUITE-ALL.zip`** 一键部署完整 Anne 3.0 刷特 + 黑板 + 全兵种状态机体系（切勿与 `GP-22` 混装） |",
        "",
        "---",
        "",
        "## 二、编译环境与运行平台标准",
        "",
        "| 项目 | 标准规格 |",
        "| --- | --- |",
        "| **SourcePawn 编译器** | **`SourcePawn Compiler 1.12.0.7263`**（锁定 SM 1.12，规避 SM 1.13 `Address` 64 位化对 `left4dhooks` 的破坏） |",
        "| **插件运行环境** | `SourceMod >= 1.12.0` + `Metamod:Source >= 1.12.0`（`.smx` 字节码默认跨平台支持 Linux & Windows SRCDS；依赖特定平台签名或扩展的插件已在总表单独标注） |",
        "| **C++ 原生拓展编译环境** | **Linux x86** (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc`, `.ext.2.l4d2.so`) + **Windows x86** (`MSVC x86`, `.ext.2.l4d2.dll`) \\| `hl2sdk-l4d2` + `SM SDK 1.12 (API v8)` |",
        "| **一键本地/远程重编译** | `./scripts/compile.sh --all`（同时扫描 `plugins/*/*` 与 `anne-ai/plugins/*`，自动探测 Linux 本地、SSH `pve-yma` 或 Docker 后端） |",
        "",
        "---",
        "",
        "## 三、整包与分类合集一键下载",
        "",
        "> 所有 `.zip` 发布包内部均已按 `addons/sourcemod/{plugins,extensions,gamedata,translations,configs,scripting/include}` 标准层级打包，**直接解压覆盖至服务端 `left4dead2/` 目录即可**（涉及数据库或自定义配置的模板以 `.example` 结尾，请按各自说明重命名修改）。",
        "",
        "### 1. 方向一：通用独立模块合集（按需选装）",
        "",
        "| 合集编号 | 合集范围 | 一键下载直链 (Latest Release) |",
        "| --- | --- | --- |",
        f"| **`L4D2-STANDALONE-ALL`** | **方向一总合集**：全部通用独立 C++ 拓展（`EXT-01..{st_ext_count:02d}`）+ 全部五大分类通用插件（`GP/SRV/STA/FIX/FUN`） | [📦 下载 `L4D2-STANDALONE-ALL.zip`]({RELEASE_BASE}/L4D2-STANDALONE-ALL.zip) |",
        f"| **`L4D2-BUNDLE-EXT`** | 通用原生与定制 C++ 拓展合集（`EXT-01..{st_ext_count:02d}`，含原生 `.so` / `.dll`） | [📦 下载 `L4D2-BUNDLE-EXT.zip`]({RELEASE_BASE}/L4D2-BUNDLE-EXT.zip) |",
        f"| **`L4D2-BUNDLE-GP`** | 游戏机制、导演刷特与战斗平衡合集（`GP-*`） | [📦 下载 `L4D2-BUNDLE-GP.zip`]({RELEASE_BASE}/L4D2-BUNDLE-GP.zip) |",
        f"| **`L4D2-BUNDLE-SRV`** | 服管运营与竞技对抗合集（`SRV-*`） | [📦 下载 `L4D2-BUNDLE-SRV.zip`]({RELEASE_BASE}/L4D2-BUNDLE-SRV.zip) |",
        f"| **`L4D2-BUNDLE-STA`** | 积分统计、RPG 商店与称号 HUD 合集（`STA-*`） | [📦 下载 `L4D2-BUNDLE-STA.zip`]({RELEASE_BASE}/L4D2-BUNDLE-STA.zip) |",
        f"| **`L4D2-BUNDLE-FIX`** | 漏洞修复与稳定防护合集（`FIX-*`） | [📦 下载 `L4D2-BUNDLE-FIX.zip`]({RELEASE_BASE}/L4D2-BUNDLE-FIX.zip) |",
        f"| **`L4D2-BUNDLE-FUN`** | 趣味娱乐与外观特效合集（`FUN-*`） | [📦 下载 `L4D2-BUNDLE-FUN.zip`]({RELEASE_BASE}/L4D2-BUNDLE-FUN.zip) |",
        "",
        "### 2. 方向二：Anne 特感 AI 强协同整套包 & 全仓总包",
        "",
        "| 合集编号 | 合集范围 | 一键下载直链 (Latest Release) |",
        "| --- | --- | --- |",
        f"| **`ANNE-AI-SUITE-ALL`** | **方向二完整运行栈（强烈推荐）**：一次性打包 `ANNE-EXT-01..02` + `EXT-06 (actions)` + `ANNE-AI-01..19` 及全套配套 GameData / 头文件 / 翻译 | [📦 下载 `ANNE-AI-SUITE-ALL.zip`]({RELEASE_BASE}/ANNE-AI-SUITE-ALL.zip) |",
        f"| **`L4D2-BUNDLE-ALL`** | **全仓终极总包**：包含方向一 + 方向二全仓所有拓展、插件与共享资产 | [📦 下载 `L4D2-BUNDLE-ALL.zip`]({RELEASE_BASE}/L4D2-BUNDLE-ALL.zip) |",
        "",
        "---",
        "",
        "<!-- CATALOG:START -->",
        "",
        "## 四、第一部分：通用独立拓展与插件（Standalone Modules）",
        "",
        "> 本部分所有模块均遵循**单一职责、零私有耦合**原则拆分：任何服主均可按表格单点下载 `.zip` 或 `.smx`/`.so`/`.dll` 独立部署。若无需整套 Anne 3.0 C++ AI 体系，可直接使用 `GP-21 (dirspawn)` + `GP-22 (hardsi_core_2)` 实现纯 SourcePawn 轻量多特与特感增强。",
        "",
    ]

    render_section_tables(STANDALONE_SECTIONS, all_by_cat, lines)

    lines.extend(
        [
            "---",
            "",
            "## 五、第二部分：Anne 特感 AI 增强与刷特强协同体系（Anne AI Integrated Suite）",
            "",
            "> **协同架构与整套部署说明（Dependency Chain）**：",
            "> 1. **底层三维原生 C++ 驱动底座**：",
            ">    - **`ANNE-EXT-01` (`anne_spawn_accel`)**：提供有向 Nav 路网拓扑距离场、SIMD 批量 PVS 可见性剔除与多线程视线/落点安全射线池，支撑 `ANNE-AI-01 (infected_control)`、`ANNE-AI-10 (l4d_target_override)`、`ANNE-AI-12 (tank_stuck_teleport)` 与 `ANNE-AI-16 (navgraph_export)` 在高特并发下保持帧率平稳。",
            ">    - **`ANNE-EXT-02` (`anne_nextbot`)**：专注向 SourcePawn 零拷贝推送 `PathFollower::Update` 寻路路径段快照与抛物线跳跃安全校验（已剥离通用 Bot 防崩与节流 Detour，可与方向一的 **`EXT-05` (`l4d2_bot_perf_guard`)** 零冲突同时加载！）。",
            ">    - **`EXT-06` (`actions >= 3.7.6-anne.2`)**：NextBot 行为状态机接管框架（已内置于 **`ANNE-AI-SUITE-ALL.zip`** 中），为 `ANNE-AI-03..09` 全兵种 3.0 状态机提供 `OnShoved` / `OnStuck` 反射与子状态机栈。",
            "> 2. **上层状态机与运营闭环（`ANNE-AI-01..19`）**：由 `ANNE-AI-01` 有向路网找点刷特、`ANNE-AI-02` 共享态势黑板、`ANNE-AI-03..09` 七大特感/Tank 3.0 状态机、`ANNE-AI-10..15` 选靶/限流/防卡/推挤/自适应难度，以及 `ANNE-AI-17..19` 刷特投票、状态面板与内鬼配额共同组成。**部署本体系时请勿同时加载 `GP-22 (hardsi_core_2)`**；涉及跨服数据库持久化的模块（`ANNE-AI-15/17/19`）可按需搭配方向一的 `SRV-01 (anne_db)`。",
            "",
        ]
    )

    render_section_tables(ANNE_AI_SECTIONS, all_by_cat, lines)

    lines.extend(
        [
            "<!-- CATALOG:END -->",
            "",
            "---",
            "",
            "## 六、仓库目录结构与开发者维护指南",
            "",
            "```text",
            "L4d2_plugins/",
            f"├── extensions/                # [方向一 · EXT-01..{st_ext_count:02d}] 通用独立原生 C++ 拓展与二进制 (.so / .dll)",
            "├── plugins/                   # [方向一 · 通用独立 SourcePawn 插件]",
            "│   ├── gameplay/              # [GP-01..23]  游戏机制、Tank 平衡、导演多特 (dirspawn) 与轻量 HardSI",
            "│   ├── server/                # [SRV-01..33] 服管运营、数据库连接中心 (anne_db)、投票、ReadyUp/Pause",
            "│   ├── stats-rpg/             # [STA-01..11] 积分排行 (l4d_stats)、RPG 商店、称号系统与脚本 HUD",
            "│   ├── fixes/                 # [FIX-01..12] 引擎/机制 Bug 修复与防崩保护",
            "│   └── fun/                   # [FUN-01..06] 跳舞动作、装饰帽子、可靠声道命中反馈 (hitsound) 与娱乐特效",
            "├── anne-ai/                   # [方向二 · Anne 特感 AI 增强与刷特强协同体系]",
            "│   ├── extensions/            # [ANNE-EXT-01..02] anne_spawn_accel 路网加速与 anne_nextbot 寻路快照拓展",
            "│   └── plugins/               # [ANNE-AI-01..19]  infected_control 刷特、黑板与 Actions 3.0 全兵种状态机",
            "├── include/                   # 跨插件共享公共 .inc 头文件唯一权威目录",
            "├── gamedata/                  # 扩展与插件所需的 GameData (.txt / .games.txt)",
            "├── translations/              # 多语言翻译文件 (.phrases.txt)",
            "├── configs/                   # 默认脱敏配置模板 (sourcemod/ data/ cfg_sourcemod/) 与建表 SQL (sql/)",
            "├── tools/sourcemod-1.12/      # 随仓锁定的 SourcePawn Compiler 1.12.0.7263 工具链",
            "└── scripts/                   # 编译 (compile.sh)、总表生成 (generate_catalog.py) 与打包校验脚本",
            "```",
            "",
            "### 常用开发校验命令",
            "",
            "```bash",
            "# 1. 全量并行重编译所有插件（同时覆盖 plugins/*/* 与 anne-ai/plugins/*）",
            "./scripts/compile.sh --all --jobs 8",
            "",
            "# 2. 根据各目录 meta.json 重新生成根 README.md 总目录",
            "python3 scripts/generate_catalog.py --write",
            "",
            "# 3. 校验元数据完整性、凭据脱敏红线并构建本地 Release .zip 包",
            "#    （本地刚编完 Linux .so、尚待 GitHub Actions Windows MSVC 构建 .dll 时可加 --allow-missing-win-dll）",
            "python3 scripts/validate_and_package.py --out-dir dist/releases",
            "```",
            "",
        ]
    )
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate or verify root README.md catalog.")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--write", action="store_true", help="Write generated README.md to repo root")
    group.add_argument("--check", action="store_true", help="Verify README.md is up-to-date")
    args = parser.parse_args()

    readme_path = REPO_ROOT / "README.md"
    rendered = render_readme()

    if args.check:
        if not readme_path.is_file():
            print("README.md does not exist. Run: python3 scripts/generate_catalog.py --write", file=sys.stderr)
            return 1
        current = readme_path.read_text(encoding="utf-8")
        if current != rendered:
            print(
                "README.md is out of sync with meta.json files. Run: python3 scripts/generate_catalog.py --write",
                file=sys.stderr,
            )
            return 1
        print("README.md catalog check PASSED.")
        return 0

    readme_path.write_text(rendered, encoding="utf-8")
    print(f"Wrote {readme_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
