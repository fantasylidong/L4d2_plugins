#!/usr/bin/env python3
"""
Validate repository metadata, GitHub Actions workflow YAML/expressions, dependencies,
binary headers, and credential safety, and optionally package individual <ID>-<slug>.zip
+ category/track L4D2-BUNDLE-*.zip / L4D2-STANDALONE-ALL.zip / ANNE-AI-SUITE-ALL.zip archives
for GitHub Releases.
"""

from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import re
import sys
import zipfile
from pathlib import Path
from typing import Any

try:
    import yaml  # type: ignore[import-untyped]
except ImportError:
    yaml = None

REPO_ROOT = Path(__file__).resolve().parent.parent

# category -> (id_prefix, category_bundle_name_or_empty, expected_type, track)
CATEGORY_SPECS: dict[str, tuple[str, str, str, str]] = {
    "extensions": ("EXT", "L4D2-BUNDLE-EXT", "extension", "standalone"),
    "gameplay": ("GP", "L4D2-BUNDLE-GP", "plugin", "standalone"),
    "server": ("SRV", "L4D2-BUNDLE-SRV", "plugin", "standalone"),
    "stats-rpg": ("STA", "L4D2-BUNDLE-STA", "plugin", "standalone"),
    "fixes": ("FIX", "L4D2-BUNDLE-FIX", "plugin", "standalone"),
    "fun": ("FUN", "L4D2-BUNDLE-FUN", "plugin", "standalone"),
    "anne-ext": ("ANNE-EXT", "", "extension", "anne-ai"),
    "anne-ai": ("ANNE-AI", "", "plugin", "anne-ai"),
}

TRACK1_PLUGIN_CATEGORIES = ("gameplay", "server", "stats-rpg", "fixes", "fun")

VALID_PLATFORMS = {
    "smx-cross-platform",
    "smx-cross-platform-gamedata",
    "smx-linux-only",
    "native-ext-dual-x86",
    "native-ext-linux-x86",
}

PRIVATE_PATH_RE = re.compile(
    r"l4d2_private_license|l4d2_player_attr|l4d2_player_weapon_attrs|"
    r"l4d2_pwa_|l4d2_pma_|l4d2_weaponinfo_|l4d2_combat_telemetry|"
    r"anne_status_privacy|anne_srcds_master_register|anne_server_redirect",
    re.IGNORECASE,
)

# Built via concatenation so scanning this file itself never triggers literal matches,
# and scripts/validate_and_package.py is also skipped during repo text scan.
FORBIDDEN_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("Leaked Steam Web API Key", re.compile("C7B3" + "FC46", re.IGNORECASE)),
    ("Leaked DB Password", re.compile("anne" + "123", re.IGNORECASE)),
    ("Private Domain (*.trygek.com)", re.compile(r"trygek\.com", re.IGNORECASE)),
    ("Private Server IP (188.40.130.186)", re.compile(r"188\.40\.130\.186")),
    ("Private LAN IP (10.0.0.168)", re.compile(r"10\.0\.0\.168")),
    ("Personal SteamID64", re.compile("7656119" + "8203126935")),
    ("Real Player SteamID2", re.compile(r"STEAM_[01]:[01]:[1-9][0-9]{4,}")),
]

BINARY_SUFFIXES = {".smx", ".so", ".dll", ".exe", ".zip", ".gz", ".xz", ".vpk", ".mdl", ".vtf", ".mp3", ".wav"}


def validate_workflow_expression_string(text: str, node_path: str, rel_file: str, errors: list[str]) -> int:
    """Verify every '${{' in a parsed YAML string has a matching '}}' and no inline '#'."""
    count = 0
    depth = 0
    in_sq = False
    i = 0
    while i < len(text):
        if depth == 0:
            if text.startswith("${{", i):
                depth = 1
                in_sq = False
                count += 1
                i += 3
                continue
            i += 1
        else:
            ch = text[i]
            if ch == "'":
                if in_sq and i + 1 < len(text) and text[i + 1] == "'":
                    i += 2
                    continue
                in_sq = not in_sq
                i += 1
                continue
            if not in_sq and text.startswith("}}", i):
                depth = 0
                i += 2
                continue
            if not in_sq and text.startswith("${{", i):
                errors.append(f"[WORKFLOW] Nested unclosed '${{{{' in {rel_file} ({node_path}): {text!r}")
                return count
            if not in_sq and ch == "#":
                errors.append(
                    f"[WORKFLOW] Unquoted '#' inside '${{{{ ... }}}}' expression in {rel_file} ({node_path}): {text!r}"
                )
                return count
            if not in_sq and ch in ("\r", "\n"):
                errors.append(f"[WORKFLOW] Multi-line unclosed '${{{{' in {rel_file} ({node_path}): {text!r}")
                return count
            i += 1

    if depth != 0:
        errors.append(
            f"[WORKFLOW] Unclosed '${{{{' expression (truncated by YAML '#' comment?) in {rel_file} ({node_path}): {text!r}"
        )
    return count


def validate_github_workflows(errors: list[str]) -> int:
    wf_dir = REPO_ROOT / ".github" / "workflows"
    if not wf_dir.is_dir():
        return 0
    wf_files = sorted(list(wf_dir.glob("*.yml")) + list(wf_dir.glob("*.yaml")))
    if not wf_files or yaml is None:
        return 0

    for wf in wf_files:
        rel = wf.relative_to(REPO_ROOT).as_posix()
        raw = wf.read_text(encoding="utf-8")
        try:
            doc = yaml.safe_load(raw)
        except Exception as exc:
            errors.append(f"[WORKFLOW] Invalid YAML in {rel}: {exc}")
            continue

        if not isinstance(doc, dict) or not isinstance(doc.get("jobs"), dict):
            errors.append(f"[WORKFLOW] Missing top-level 'jobs' mapping in {rel}")
            continue

        def walk(node: Any, path: str) -> int:
            total = 0
            if isinstance(node, dict):
                for k, v in node.items():
                    if isinstance(k, str):
                        total += validate_workflow_expression_string(k, f"{path}.<key:{k}>", rel, errors)
                    total += walk(v, f"{path}.{k}")
            elif isinstance(node, list):
                for idx, item in enumerate(node):
                    total += walk(item, f"{path}[{idx}]")
            elif isinstance(node, str):
                total += validate_workflow_expression_string(node, path, rel, errors)
            return total

        ast_expr_count = walk(doc, "root")
        raw_expr_count = sum(
            line.count("${{") for line in raw.splitlines() if not line.lstrip().startswith("#")
        )
        if ast_expr_count != raw_expr_count:
            errors.append(
                f"[WORKFLOW] Parsed expression count ({ast_expr_count}) != raw non-comment '${{{{' count "
                f"({raw_expr_count}) in {rel} (check for unquoted '#' truncating YAML lines)"
            )
    return len(wf_files)


def scan_security_and_private_files(errors: list[str]) -> int:
    scanned_files = 0
    self_path = Path(__file__).resolve()
    for root, dirs, files in os.walk(REPO_ROOT):
        dirs[:] = [d for d in dirs if d not in {".git", "dist", "__pycache__"}]
        root_path = Path(root)
        for fname in files:
            fpath = (root_path / fname).resolve()
            rel = fpath.relative_to(REPO_ROOT).as_posix()

            if PRIVATE_PATH_RE.search(rel):
                errors.append(f"[PRIVATE-FILE] Forbidden private asset present in repo: {rel}")
                continue

            if fpath == self_path or fpath.suffix.lower() in BINARY_SUFFIXES:
                continue

            scanned_files += 1
            try:
                content = fpath.read_text(encoding="utf-8", errors="ignore")
            except OSError as exc:
                errors.append(f"[IO] Failed reading {rel}: {exc}")
                continue

            for label, pat in FORBIDDEN_PATTERNS:
                if label == "Real Player SteamID2" and rel.startswith("tools/sourcemod-1.12/"):
                    continue
                match = pat.search(content)
                if match:
                    line_no = content.count("\n", 0, match.start()) + 1
                    errors.append(
                        f"[CREDENTIAL-GUARD] {label} matched '{match.group(0)}' in {rel}:{line_no}"
                    )
    return scanned_files


def discover_item_dirs(errors: list[str]) -> list[tuple[str, Path]]:
    items: list[tuple[str, Path]] = []

    # Track 1: extensions/*
    ext_root = REPO_ROOT / "extensions"
    if ext_root.is_dir():
        for child in sorted(ext_root.iterdir()):
            if child.is_dir() and not child.name.startswith("."):
                items.append(("extensions", child))

    # Track 1: plugins/{gameplay,server,stats-rpg,fixes,fun}/*
    plugins_root = REPO_ROOT / "plugins"
    if plugins_root.is_dir():
        for sub in sorted(plugins_root.iterdir()):
            if sub.is_dir() and not sub.name.startswith(".") and sub.name not in TRACK1_PLUGIN_CATEGORIES:
                errors.append(
                    f"[LAYOUT] Unexpected plugin category directory 'plugins/{sub.name}' "
                    f"(allowed: {list(TRACK1_PLUGIN_CATEGORIES)})"
                )
        for cat in TRACK1_PLUGIN_CATEGORIES:
            cat_dir = plugins_root / cat
            if not cat_dir.is_dir():
                continue
            for child in sorted(cat_dir.iterdir()):
                if child.is_dir() and not child.name.startswith("."):
                    items.append((cat, child))

    # Track 2: anne-ai/{extensions,plugins}/*
    anne_root = REPO_ROOT / "anne-ai"
    if anne_root.is_dir():
        for sub in sorted(anne_root.iterdir()):
            if sub.is_dir() and not sub.name.startswith(".") and sub.name not in {"extensions", "plugins"}:
                errors.append(
                    f"[LAYOUT] Unexpected directory 'anne-ai/{sub.name}' (allowed: ['extensions', 'plugins'])"
                )
        anne_ext_root = anne_root / "extensions"
        if anne_ext_root.is_dir():
            for child in sorted(anne_ext_root.iterdir()):
                if child.is_dir() and not child.name.startswith("."):
                    items.append(("anne-ext", child))
        anne_plugins_root = anne_root / "plugins"
        if anne_plugins_root.is_dir():
            for child in sorted(anne_plugins_root.iterdir()):
                if child.is_dir() and not child.name.startswith("."):
                    items.append(("anne-ai", child))

    return items


def validate_items(
    items: list[tuple[str, Path]],
    errors: list[str],
    allow_missing_win_dll: bool = False,
) -> list[dict[str, Any]]:
    seen_ids: dict[str, str] = {}
    seen_slugs: dict[str, str] = {}
    cat_numbers: dict[str, list[int]] = {cat: [] for cat in CATEGORY_SPECS}
    validated: list[dict[str, Any]] = []

    for expected_cat, item_dir in items:
        rel_dir = item_dir.relative_to(REPO_ROOT).as_posix()
        meta_path = item_dir / "meta.json"
        readme_path = item_dir / "README.md"

        if not meta_path.is_file():
            errors.append(f"[META] Missing meta.json in {rel_dir}")
            continue
        if not readme_path.is_file() or readme_path.stat().st_size < 40:
            errors.append(f"[README] Missing or empty README.md in {rel_dir}")

        try:
            meta = json.loads(meta_path.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"[META] Invalid JSON in {rel_dir}/meta.json: {exc}")
            continue

        for req_field in ("id", "slug", "name_cn", "category", "type", "version", "summary", "platform"):
            if not meta.get(req_field):
                errors.append(f"[META] Missing required field '{req_field}' in {rel_dir}/meta.json")

        item_id = str(meta.get("id", ""))
        slug = str(meta.get("slug", ""))
        cat = str(meta.get("category", ""))
        item_type = str(meta.get("type", ""))
        platform = str(meta.get("platform", ""))

        if slug != item_dir.name:
            errors.append(f"[META] slug '{slug}' does not match folder name '{item_dir.name}' ({rel_dir})")
        if cat != expected_cat:
            errors.append(f"[META] category '{cat}' does not match parent '{expected_cat}' ({rel_dir})")

        expected_prefix, _, expected_type, _ = CATEGORY_SPECS[expected_cat]
        m_id = re.match(rf"^{re.escape(expected_prefix)}-(\d{{2,3}})$", item_id)
        if not m_id:
            errors.append(
                f"[ID] Invalid ID '{item_id}' in {rel_dir} (expected '{expected_prefix}-XX')"
            )
        else:
            cat_numbers[expected_cat].append(int(m_id.group(1)))

        if item_id in seen_ids:
            errors.append(f"[ID] Duplicate catalog ID '{item_id}' in {rel_dir} and {seen_ids[item_id]}")
        else:
            seen_ids[item_id] = rel_dir

        if slug in seen_slugs:
            errors.append(f"[SLUG] Duplicate slug '{slug}' in {rel_dir} and {seen_slugs[slug]}")
        else:
            seen_slugs[slug] = rel_dir

        if platform not in VALID_PLATFORMS:
            errors.append(
                f"[PLATFORM] Invalid platform '{platform}' in {rel_dir} (allowed: {sorted(VALID_PLATFORMS)})"
            )

        if item_type != expected_type:
            errors.append(
                f"[TYPE] Items in '{expected_cat}' must have type='{expected_type}', got '{item_type}' ({rel_dir})"
            )

        if item_type == "plugin":
            entries = meta.get("entries") or []
            if not entries:
                errors.append(f"[ENTRIES] Plugin {rel_dir} declares no entries")
            for entry in entries:
                sp_rel = entry.get("sp", "")
                smx_rel = entry.get("smx", "")
                sp_file = item_dir / sp_rel
                smx_file = item_dir / smx_rel
                if not sp_rel or not sp_file.is_file():
                    errors.append(f"[SP] Missing source '{sp_rel}' in {rel_dir}")
                if not smx_rel or not smx_file.is_file():
                    errors.append(f"[SMX] Missing compiled binary '{smx_rel}' in {rel_dir}")
                else:
                    magic = smx_file.read_bytes()[:4]
                    if magic != b"FFPS":
                        errors.append(
                            f"[SMX] Invalid SourceMod binary magic ({magic!r}) in {rel_dir}/{smx_rel}"
                        )
        elif item_type == "extension":
            bins = meta.get("binaries") or {}
            linux_rel = bins.get("linux", "")
            win_rel = bins.get("windows", "")
            auto_rel = bins.get("autoload", "")
            if not linux_rel or not (item_dir / linux_rel).is_file():
                errors.append(f"[EXT] Missing Linux .so '{linux_rel}' in {rel_dir}")
            elif (item_dir / linux_rel).read_bytes()[:4] != b"\x7fELF":
                errors.append(f"[EXT] Invalid ELF header in {rel_dir}/{linux_rel}")

            if platform == "native-ext-dual-x86":
                if not win_rel:
                    errors.append(f"[EXT] Missing binaries.windows declaration in {rel_dir}/meta.json")
                elif (item_dir / win_rel).is_file():
                    if (item_dir / win_rel).read_bytes()[:2] != b"MZ":
                        errors.append(f"[EXT] Invalid PE/DLL header in {rel_dir}/{win_rel}")
                elif not allow_missing_win_dll:
                    errors.append(f"[EXT] Missing Windows .dll '{win_rel}' in {rel_dir}")
            elif win_rel and (item_dir / win_rel).is_file():
                if (item_dir / win_rel).read_bytes()[:2] != b"MZ":
                    errors.append(f"[EXT] Invalid PE/DLL header in {rel_dir}/{win_rel}")

            if not auto_rel or not (item_dir / auto_rel).is_file():
                errors.append(f"[EXT] Missing .autoload '{auto_rel}' in {rel_dir}")

        for field_name in ("public_includes", "gamedata", "translations", "configs"):
            for ref in meta.get(field_name) or []:
                ref_path = (REPO_ROOT / ref).resolve()
                if not ref_path.exists():
                    errors.append(
                        f"[DEP] Missing {field_name} path '{ref}' referenced by {rel_dir}/meta.json"
                    )

        for extra in meta.get("extra_files") or []:
            src_rel = extra.get("src", "")
            src_p = (item_dir / src_rel) if not (REPO_ROOT / src_rel).exists() else (REPO_ROOT / src_rel)
            if not src_rel or not src_p.exists():
                errors.append(f"[DEP] Missing extra_files src '{src_rel}' in {rel_dir}/meta.json")

        meta["_dir"] = item_dir
        validated.append(meta)

    # Verify sequential gapless 01..N numbering per populated category
    for cat, nums in cat_numbers.items():
        if not nums:
            continue
        prefix = CATEGORY_SPECS[cat][0]
        sorted_nums = sorted(nums)
        expected_nums = list(range(1, len(sorted_nums) + 1))
        if sorted_nums != expected_nums:
            errors.append(
                f"[ID-SEQ] Non-sequential IDs in category '{cat}' ({prefix}): "
                f"got {sorted_nums}, expected 1..{len(sorted_nums)}"
            )

    # Verify related_items and optional_dependencies reference valid existing catalog IDs
    for meta in validated:
        rel_dir = meta["_dir"].relative_to(REPO_ROOT).as_posix()
        for field_name in ("related_items", "optional_dependencies"):
            for rel_id in meta.get(field_name) or []:
                if rel_id not in seen_ids:
                    errors.append(
                        f"[RELATED] Unknown catalog ID '{rel_id}' in {field_name} of {rel_dir}/meta.json"
                    )

    return validated


def map_repo_dep_to_archive_paths(ref: str) -> list[tuple[Path, str]]:
    """Map a repo-relative shared asset path (or directory) to L4D2 server drop-in paths."""
    src_path = REPO_ROOT / ref
    pairs: list[tuple[Path, str]] = []

    def map_single(file_path: Path) -> str:
        rel = file_path.relative_to(REPO_ROOT).as_posix()
        if rel.startswith("include/"):
            return "addons/sourcemod/scripting/" + rel
        if rel.startswith("gamedata/"):
            return "addons/sourcemod/" + rel
        if rel.startswith("translations/"):
            return "addons/sourcemod/" + rel
        if rel.startswith("configs/sourcemod/"):
            return "addons/sourcemod/configs/" + rel[len("configs/sourcemod/") :]
        if rel.startswith("configs/data/"):
            return "addons/sourcemod/data/" + rel[len("configs/data/") :]
        if rel.startswith("configs/cfg_sourcemod/"):
            return "cfg/sourcemod/" + rel[len("configs/cfg_sourcemod/") :]
        if rel.startswith("configs/sql/"):
            return "sql/" + rel[len("configs/sql/") :]
        return rel

    if src_path.is_file():
        pairs.append((src_path, map_single(src_path)))
    elif src_path.is_dir():
        for root, _, files in os.walk(src_path):
            for fname in sorted(files):
                fp = Path(root) / fname
                pairs.append((fp, map_single(fp)))
    return pairs


def collect_item_archive_entries(meta: dict[str, Any]) -> dict[str, Path]:
    """Return {archive_rel_path: host_file_path} for a single plugin/extension."""
    item_dir: Path = meta["_dir"]
    entries_map: dict[str, Path] = {}

    if meta["type"] == "plugin":
        for entry in meta.get("entries") or []:
            smx_file = item_dir / entry["smx"]
            install_to = entry.get("install_to") or f"addons/sourcemod/plugins/{smx_file.name}"
            entries_map[install_to] = smx_file
    else:
        bins = meta.get("binaries") or {}
        for key in ("linux", "windows", "autoload"):
            rel = bins.get(key)
            if rel and (item_dir / rel).is_file():
                src = item_dir / rel
                entries_map[f"addons/sourcemod/extensions/{src.name}"] = src

    for field_name in ("public_includes", "gamedata", "translations", "configs"):
        for ref in meta.get(field_name) or []:
            for host_p, arc_p in map_repo_dep_to_archive_paths(ref):
                entries_map[arc_p] = host_p

    for extra in meta.get("extra_files") or []:
        src_rel = extra["src"]
        dst_rel = extra["dest"]
        src_p = (item_dir / src_rel) if (item_dir / src_rel).exists() else (REPO_ROOT / src_rel)
        if src_p.is_file():
            entries_map[dst_rel] = src_p
        elif src_p.is_dir():
            for root, _, files in os.walk(src_p):
                for fname in sorted(files):
                    fp = Path(root) / fname
                    sub = fp.relative_to(src_p).as_posix()
                    entries_map[f"{dst_rel.rstrip('/')}/{sub}"] = fp

    return entries_map


def write_bundle_archive(out_path: Path, files_map: dict[str, Path], info_text: str, root_readme: Path | None = None) -> Path:
    with zipfile.ZipFile(out_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for arc_path, host_path in sorted(files_map.items()):
            zf.write(host_path, arc_path)
        if root_readme is not None and root_readme.is_file():
            zf.write(root_readme, "README.md")
        zf.writestr("BUILD_INFO.txt", info_text)
    return out_path


def package_all(
    validated: list[dict[str, Any]],
    out_dir: Path,
    build_number: str,
    commit_sha: str,
) -> list[Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    built_utc = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    created_archives: list[Path] = []

    cat_order = list(CATEGORY_SPECS.keys())
    bundle_files: dict[str, dict[str, Path]] = {cat: {} for cat in CATEGORY_SPECS}
    standalone_all_files: dict[str, Path] = {}
    standalone_item_count = 0
    anne_suite_files: dict[str, Path] = {}
    anne_suite_item_count = 0
    all_bundle_files: dict[str, Path] = {}

    def id_sort_key(m: dict[str, Any]) -> tuple[int, int]:
        parts = m["id"].rsplit("-", 1)
        c_idx = cat_order.index(m["category"]) if m["category"] in cat_order else 99
        return (c_idx, int(parts[1]))

    for meta in sorted(validated, key=id_sort_key):
        item_id = meta["id"]
        slug = meta["slug"]
        cat = meta["category"]
        track = CATEGORY_SPECS[cat][3]
        item_dir: Path = meta["_dir"]

        files_map = collect_item_archive_entries(meta)
        zip_name = f"{item_id}-{slug}.zip"
        zip_path = out_dir / zip_name

        # ANNE-AI-SUITE-ALL includes all Track 2 items (ANNE-EXT-* + ANNE-AI-*) PLUS EXT-06 (actions)
        in_standalone = track == "standalone"
        in_anne_suite = (track == "anne-ai") or (cat == "extensions" and slug == "actions")

        if in_standalone:
            standalone_item_count += 1
        if in_anne_suite:
            anne_suite_item_count += 1

        build_info = (
            f"Catalog ID : {item_id}\n"
            f"Name       : {meta['name_cn']} ({slug})\n"
            f"Version    : {meta['version']}\n"
            f"Category   : {cat}\n"
            f"Track      : {track}\n"
            f"Platform   : {meta['platform']}\n"
            f"Compiler   : {meta.get('compiler', 'spcomp64 1.12.0.7263')}\n"
            f"Build      : #{build_number}\n"
            f"Commit     : {commit_sha}\n"
            f"Built UTC  : {built_utc}\n"
            f"Repository : https://github.com/fantasylidong/L4d2_plugins\n"
        )

        with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
            for arc_path, host_path in sorted(files_map.items()):
                zf.write(host_path, arc_path)
                bundle_files[cat][arc_path] = host_path
                all_bundle_files[arc_path] = host_path
                if in_standalone:
                    standalone_all_files[arc_path] = host_path
                if in_anne_suite:
                    anne_suite_files[arc_path] = host_path

            readme_file = item_dir / "README.md"
            if readme_file.is_file():
                zf.write(readme_file, "README.md")
                doc_arc = f"docs/{item_id}-{slug}.md"
                bundle_files[cat][doc_arc] = readme_file
                all_bundle_files[doc_arc] = readme_file
                if in_standalone:
                    standalone_all_files[doc_arc] = readme_file
                if in_anne_suite:
                    anne_suite_files[doc_arc] = readme_file
            zf.writestr("BUILD_INFO.txt", build_info)

        created_archives.append(zip_path)

    # Track 1 per-category bundles (L4D2-BUNDLE-{EXT,GP,SRV,STA,FIX,FUN}.zip)
    for cat, (_prefix, bundle_name, _etype, _track) in CATEGORY_SPECS.items():
        if not bundle_name:
            continue
        cat_map = bundle_files[cat]
        if not cat_map:
            continue
        b_info = (
            f"Bundle     : {bundle_name}\n"
            f"Category   : {cat}\n"
            f"Build      : #{build_number}\n"
            f"Commit     : {commit_sha}\n"
            f"Built UTC  : {built_utc}\n"
            f"Files      : {len(cat_map)}\n"
            f"Repository : https://github.com/fantasylidong/L4d2_plugins\n"
        )
        created_archives.append(write_bundle_archive(out_dir / f"{bundle_name}.zip", cat_map, b_info))

    # Track 1 aggregated bundle: L4D2-STANDALONE-ALL.zip
    if standalone_all_files:
        st_info = (
            f"Bundle     : L4D2-STANDALONE-ALL\n"
            f"Track      : Direction 1 - Universal Standalone Extensions & Plugins\n"
            f"Total Items: {standalone_item_count}\n"
            f"Files      : {len(standalone_all_files)}\n"
            f"Build      : #{build_number}\n"
            f"Commit     : {commit_sha}\n"
            f"Built UTC  : {built_utc}\n"
            f"Repository : https://github.com/fantasylidong/L4d2_plugins\n"
        )
        created_archives.append(
            write_bundle_archive(out_dir / "L4D2-STANDALONE-ALL.zip", standalone_all_files, st_info)
        )

    # Track 2 aggregated bundle: ANNE-AI-SUITE-ALL.zip (includes ANNE-EXT-* + ANNE-AI-* + EXT-06 actions)
    if anne_suite_files:
        anne_info = (
            f"Bundle     : ANNE-AI-SUITE-ALL\n"
            f"Track      : Direction 2 - Anne Special Infected AI & Directed NavGraph Spawning Suite\n"
            f"Included   : ANNE-EXT-* + ANNE-AI-* + EXT-06 (actions)\n"
            f"Total Items: {anne_suite_item_count}\n"
            f"Files      : {len(anne_suite_files)}\n"
            f"Build      : #{build_number}\n"
            f"Commit     : {commit_sha}\n"
            f"Built UTC  : {built_utc}\n"
            f"Repository : https://github.com/fantasylidong/L4d2_plugins\n"
        )
        created_archives.append(
            write_bundle_archive(out_dir / "ANNE-AI-SUITE-ALL.zip", anne_suite_files, anne_info)
        )

    # Full repository master bundle: L4D2-BUNDLE-ALL.zip
    if all_bundle_files:
        all_info = (
            f"Bundle     : L4D2-BUNDLE-ALL\n"
            f"Total Items: {len(validated)}\n"
            f"Files      : {len(all_bundle_files)}\n"
            f"Build      : #{build_number}\n"
            f"Commit     : {commit_sha}\n"
            f"Built UTC  : {built_utc}\n"
            f"Repository : https://github.com/fantasylidong/L4d2_plugins\n"
        )
        created_archives.append(
            write_bundle_archive(
                out_dir / "L4D2-BUNDLE-ALL.zip",
                all_bundle_files,
                all_info,
                root_readme=REPO_ROOT / "README.md",
            )
        )

    # SHA256SUMS.txt
    if created_archives:
        sums_lines = []
        for zp in sorted(created_archives, key=lambda p: p.name):
            digest = hashlib.sha256(zp.read_bytes()).hexdigest()
            sums_lines.append(f"{digest}  {zp.name}")
        (out_dir / "SHA256SUMS.txt").write_text("\n".join(sums_lines) + "\n", encoding="utf-8")

    return created_archives


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate sL4d2_plugins metadata, security & build Release zips.")
    parser.add_argument("--build-number", default="local", help="CI build/run number")
    parser.add_argument("--commit-sha", default="HEAD", help="Git commit SHA")
    parser.add_argument("--out-dir", default="", help="Output directory for Release .zip packages")
    parser.add_argument("--validate-only", action="store_true", help="Run validations without building .zip files")
    parser.add_argument(
        "--allow-missing-win-dll",
        action="store_true",
        help="Allow missing Windows .dll binaries during local pre-CI validation when Linux .so is present",
    )
    parser.add_argument(
        "--allow-empty",
        action="store_true",
        help="Allow 0 catalog items (useful during initial foundation setup)",
    )
    args = parser.parse_args()

    errors: list[str] = []
    wf_checked = validate_github_workflows(errors)
    scanned = scan_security_and_private_files(errors)
    items = discover_item_dirs(errors)

    if not items and not args.allow_empty:
        errors.append("[CATALOG] No extensions/*, plugins/*/*, or anne-ai/*/* items discovered")

    validated = validate_items(items, errors, allow_missing_win_dll=args.allow_missing_win_dll)

    if errors:
        print(f"Validation FAILED with {len(errors)} error(s) (scanned {scanned} text files):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    win_note = " (with --allow-missing-win-dll)" if args.allow_missing_win_dll else ""
    print(
        f"Validation PASSED{win_note}: {len(validated)} catalog item(s) verified, "
        f"{wf_checked} workflow file(s) AST-checked, "
        f"{scanned} text file(s) clean of credentials/private assets."
    )

    if args.out_dir and not args.validate_only:
        out_path = Path(args.out_dir)
        if not out_path.is_absolute():
            out_path = REPO_ROOT / out_path
        archives = package_all(validated, out_path, args.build_number, args.commit_sha)
        print(f"Packaged {len(archives)} archive(s) into {out_path}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
