#!/usr/bin/env python3
"""
Generate or verify the root Chinese README.md master catalog from
extensions/*/meta.json and plugins/*/*/meta.json.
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

SECTIONS: list[tuple[str, str, str, str]] = [
    ("extensions", "ANNE-EXT", "1. 原生与定制 C++ 拓展（`ANNE-EXT` · `extensions/`）", "拓展"),
    ("ai-spawn", "ANNE-AI", "2. 特感 AI 与导演刷特系统（`ANNE-AI` · `plugins/ai-spawn/`）", "插件"),
    ("gameplay", "ANNE-GP", "3. 游戏机制与战斗平衡（`ANNE-GP` · `plugins/gameplay/`）", "插件"),
    ("server", "ANNE-SRV", "4. 服管运营与竞技对抗（`ANNE-SRV` · `plugins/server/`）", "插件"),
    ("stats-rpg", "ANNE-STA", "5. 积分统计、RPG 商店与称号 HUD（`ANNE-STA` · `plugins/stats-rpg/`）", "插件"),
    ("fixes", "ANNE-FIX", "6. 漏洞修复与稳定防护（`ANNE-FIX` · `plugins/fixes/`）", "插件"),
    ("fun", "ANNE-FUN", "7. 趣味娱乐与外观特效（`ANNE-FUN` · `plugins/fun/`）", "插件"),
]

PLATFORM_LABELS: dict[str, str] = {
    "smx-cross-platform": "跨平台 (`Linux / Windows`)<br>`spcomp64 1.12.0.7263`",
    "smx-cross-platform-gamedata": "跨平台 (`Linux / Windows` 含双端签名)<br>`spcomp64 1.12.0.7263`",
    "smx-linux-only": "仅 Linux (`Linux x86 SRCDS`)<br>`spcomp64 1.12.0.7263`",
    "native-ext-dual-x86": "双端原生 (`Linux x86 .so` + `Win x86 .dll`)<br>`MM:S 1.12 / SM 1.12 API v8`",
    "native-ext-linux-x86": "Linux 原生 (`Linux x86 .so`)<br>`MM:S 1.12 / SM 1.12 API v8`",
}


def load_category_items(cat: str) -> list[dict[str, Any]]:
    base = (REPO_ROOT / "extensions") if cat == "extensions" else (REPO_ROOT / "plugins" / cat)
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


def render_readme() -> str:
    all_by_cat = {cat: load_category_items(cat) for cat, _, _, _ in SECTIONS}
    ext_count = len(all_by_cat["extensions"])
    plugin_count = sum(len(v) for k, v in all_by_cat.items() if k != "extensions")

    lines: list[str] = [
        "# Anne L4D2 插件与原生拓展精选仓库 (`L4d2_plugins`)",
        "",
        "本仓库整理并持续维护电信服 / Anne 多特合作与药役对抗服务器自研及深度定制的 **Left 4 Dead 2 SourceMod 原生 C++ 拓展（Extensions）与模块化 SourcePawn 插件（Plugins）**。",
        "",
        f"当前收录：**{ext_count} 个原生/定制 C++ 拓展** 与 **{plugin_count} 个独立解耦 SourcePawn 插件**。所有项目均分配固定编号、由 **`SourcePawn Compiler 1.12.0.7263`** 统一重编译，并提供 **GitHub Raw 单文件即时直链** 与 **GitHub Releases 开箱即用 `.zip` 完整包直链**，方便服主按需自由选装。",
        "",
        "---",
        "",
        "## 一、编译环境与运行平台标准",
        "",
        "| 项目 | 标准规格 |",
        "| --- | --- |",
        "| **SourcePawn 编译器** | **`SourcePawn Compiler 1.12.0.7263`**（锁定 SM 1.12，规避 SM 1.13 `Address` 64 位化对 `left4dhooks` 的破坏） |",
        "| **插件运行环境** | `SourceMod >= 1.12.0` + `Metamod:Source >= 1.12.0`（`.smx` 字节码默认跨平台支持 Linux & Windows SRCDS；依赖特定平台签名或扩展的插件已在总表单独标注） |",
        "| **C++ 原生拓展编译环境** | **Linux x86** (`Debian 11 Clang 22`, `-fPIC -gdwarf-4 -static-libgcc`, `.ext.2.l4d2.so`) + **Windows x86** (`MSVC x86`, `.ext.2.l4d2.dll`) \\| `hl2sdk-l4d2` + `SM SDK 1.12 (API v8)` |",
        "| **一键本地/远程重编译** | `./scripts/compile.sh --all`（自动探测 Linux 本地、macOS 远程 SSH `pve-yma` 或 Docker 后端） |",
        "",
        "---",
        "",
        "## 二、整包与分类合集一键下载",
        "",
        "> 所有 `.zip` 发布包内部均已按 `addons/sourcemod/{plugins,extensions,gamedata,translations,configs,scripting/include}` 标准层级打包，**直接解压覆盖至服务端 `left4dead2/` 目录即可**（涉及数据库或自定义配置的模板以 `.example` 结尾，请按各自说明重命名修改）。",
        "",
        "| 合集编号 | 合集范围 | 一键下载直链 (Latest Release) |",
        "| --- | --- | --- |",
        f"| **`ANNE-BUNDLE-ALL`** | 全仓所有拓展 + 全部插件 + 全套 GameData / 翻译 / 头文件总包 | [📦 下载 `ANNE-BUNDLE-ALL.zip`]({RELEASE_BASE}/ANNE-BUNDLE-ALL.zip) |",
        f"| **`ANNE-BUNDLE-EXT`** | 原生与定制 C++ 拓展合集（`ANNE-EXT-*`，含双端 `.so` / `.dll`） | [📦 下载 `ANNE-BUNDLE-EXT.zip`]({RELEASE_BASE}/ANNE-BUNDLE-EXT.zip) |",
        f"| **`ANNE-BUNDLE-AI`** | 特感 AI 与导演刷特合集（`ANNE-AI-*`） | [📦 下载 `ANNE-BUNDLE-AI.zip`]({RELEASE_BASE}/ANNE-BUNDLE-AI.zip) |",
        f"| **`ANNE-BUNDLE-GP`** | 游戏机制与战斗平衡合集（`ANNE-GP-*`） | [📦 下载 `ANNE-BUNDLE-GP.zip`]({RELEASE_BASE}/ANNE-BUNDLE-GP.zip) |",
        f"| **`ANNE-BUNDLE-SRV`** | 服管运营与竞技对抗合集（`ANNE-SRV-*`） | [📦 下载 `ANNE-BUNDLE-SRV.zip`]({RELEASE_BASE}/ANNE-BUNDLE-SRV.zip) |",
        f"| **`ANNE-BUNDLE-STA`** | 积分统计、RPG 商店与称号 HUD 合集（`ANNE-STA-*`） | [📦 下载 `ANNE-BUNDLE-STA.zip`]({RELEASE_BASE}/ANNE-BUNDLE-STA.zip) |",
        f"| **`ANNE-BUNDLE-FIX`** | 漏洞修复与稳定防护合集（`ANNE-FIX-*`） | [📦 下载 `ANNE-BUNDLE-FIX.zip`]({RELEASE_BASE}/ANNE-BUNDLE-FIX.zip) |",
        f"| **`ANNE-BUNDLE-FUN`** | 趣味娱乐与外观特效合集（`ANNE-FUN-*`） | [📦 下载 `ANNE-BUNDLE-FUN.zip`]({RELEASE_BASE}/ANNE-BUNDLE-FUN.zip) |",
        "",
        "---",
        "",
        "## 三、全部分类编号总目录",
        "",
        "<!-- CATALOG:START -->",
        "",
    ]

    for cat, _prefix, heading, kind_cn in SECTIONS:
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

    lines.extend(
        [
            "<!-- CATALOG:END -->",
            "",
            "---",
            "",
            "## 四、仓库目录结构与开发者维护指南",
            "",
            "```text",
            "L4d2_plugins/",
            "├── extensions/                # [ANNE-EXT] 原生 C++ 拓展源码、补丁与双端预编译二进制 (.so / .dll)",
            "├── plugins/",
            "│   ├── ai-spawn/              # [ANNE-AI]  特感 AI 行为状态机与导航刷特系统",
            "│   ├── gameplay/              # [ANNE-GP]  游戏机制、Tank 血量/让克、减速与武器平衡",
            "│   ├── server/                # [ANNE-SRV] 服管运营、多特槽位、投票、进服选人、ReadyUp/Pause",
            "│   ├── stats-rpg/             # [ANNE-STA] 积分排行、RPG 商店、称号系统、时长准入与脚本 HUD",
            "│   ├── fixes/                 # [ANNE-FIX] 引擎/机制 Bug 修复与防崩保护",
            "│   └── fun/                   # [ANNE-FUN] 跳舞动作、装饰帽子、治疗侏儒与娱乐特效",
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
            "# 1. 全量并行重编译所有插件",
            "./scripts/compile.sh --all --jobs 8",
            "",
            "# 2. 根据各目录 meta.json 重新生成根 README.md 总目录",
            "python3 scripts/generate_catalog.py --write",
            "",
            "# 3. 校验元数据完整性、凭据脱敏红线并构建本地 Release .zip 包",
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
