#!/usr/bin/env bash
set -euo pipefail

# Cross-platform SourcePawn compiler wrapper for sL4d2_plugins.
# Uses pinned SourcePawn Compiler 1.12.0.7263 (tools/sourcemod-1.12/spcomp64).
#
# Modes:
#   1) Single file:
#      scripts/compile.sh <path/to/plugin.sp> [output.smx] [--no-strict]
#   2) Batch parallel (reads plugins/*/*/meta.json and anne-ai/plugins/*/meta.json):
#      scripts/compile.sh --all [--jobs N] [--category <cat>] [--no-strict]
#
# Backends (SPCOMP_BACKEND, default "auto"):
#   auto       - local (on Linux x86_64) -> ssh ($SPCOMP_SSH_HOST, default pve-yma) -> docker (default -> pve)
#   local      - run tools/sourcemod-1.12/spcomp64 directly on current Linux x86_64 host
#   ssh        - stream tarball to $SPCOMP_SSH_HOST and run spcomp64 natively in parallel
#   docker     - stream tarball into ubuntu:22.04 (linux/amd64) on current docker context
#   docker-pve - stream tarball into ubuntu:22.04 (linux/amd64) on docker --context pve

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
backend="${SPCOMP_BACKEND:-auto}"
ssh_host="${SPCOMP_SSH_HOST:-pve-yma}"

mode="single"
jobs="4"
category_filter=""
force_no_strict="0"
positional=()

usage() {
  cat >&2 <<'EOF'
Usage:
  scripts/compile.sh <path/to/plugin.sp> [output.smx] [--no-strict]
  scripts/compile.sh --all [--jobs N] [--category <cat>] [--no-strict]

Environment:
  SPCOMP_BACKEND   auto (default) | local | ssh | docker | docker-pve
  SPCOMP_SSH_HOST  SSH Linux x86_64 host for ssh backend (default: pve-yma)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      mode="all"
      shift
      ;;
    --jobs|-j)
      jobs="$2"
      shift 2
      ;;
    --category)
      category_filter="$2"
      shift 2
      ;;
    --no-strict)
      force_no_strict="1"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      positional+=("$1")
      shift
      ;;
  esac
done

detect_backend() {
  if [[ "$backend" != "auto" ]]; then
    printf '%s\n' "$backend"
    return 0
  fi
  if [[ "$(uname -s)" == "Linux" && "$(uname -m)" == "x86_64" ]]; then
    printf 'local\n'
    return 0
  fi
  if command -v ssh >/dev/null 2>&1 && ssh -o BatchMode=yes -o ConnectTimeout=4 "$ssh_host" true >/dev/null 2>&1; then
    printf 'ssh\n'
    return 0
  fi
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    printf 'docker\n'
    return 0
  fi
  if command -v docker >/dev/null 2>&1 && docker --context pve info >/dev/null 2>&1; then
    printf 'docker-pve\n'
    return 0
  fi
  echo "Error: No working Linux x86_64 spcomp64 backend found (tried local, ssh:$ssh_host, docker, docker-pve)." >&2
  exit 1
}

if [[ ! -f "$repo_root/tools/sourcemod-1.12/spcomp64" ]]; then
  echo "Error: Missing compiler binary $repo_root/tools/sourcemod-1.12/spcomp64" >&2
  exit 1
fi

tmp_local="$(mktemp -d "${TMPDIR:-/tmp}/sl4d2_compile.XXXXXX")"
trap 'rm -rf "$tmp_local"' EXIT
manifest_file="$tmp_local/manifest.tsv"
tar_list_file="$tmp_local/tar_paths.txt"

if [[ "$mode" == "single" ]]; then
  if [[ ${#positional[@]} -lt 1 || ${#positional[@]} -gt 2 ]]; then
    usage
    exit 2
  fi
  raw_sp="${positional[0]}"
  if [[ "$raw_sp" == /* ]]; then
    sp_abs="$raw_sp"
  else
    sp_abs="$(cd "$(dirname "$raw_sp")" && pwd)/$(basename "$raw_sp")"
  fi
  if [[ ! -f "$sp_abs" ]]; then
    echo "Error: Source file not found: $raw_sp" >&2
    exit 2
  fi
  if [[ "$sp_abs" != "$repo_root/"* ]]; then
    echo "Error: Source file must reside inside $repo_root: $sp_abs" >&2
    exit 2
  fi
  sp_rel_repo="${sp_abs#"$repo_root"/}"
  plugin_dir="$(dirname "$sp_rel_repo")"
  sp_base="$(basename "$sp_rel_repo")"

  if [[ ${#positional[@]} -ge 2 ]]; then
    raw_out="${positional[1]}"
    if [[ "$raw_out" == /* ]]; then
      out_abs="$raw_out"
    else
      out_abs="$(pwd)/$raw_out"
    fi
  else
    out_abs="${sp_abs%.sp}.smx"
  fi

  if [[ "$out_abs" == "$repo_root/"* ]]; then
    out_rel_repo="${out_abs#"$repo_root"/}"
    external_out=""
  else
    out_rel_repo="__external_out/$(basename "$out_abs")"
    external_out="$out_abs"
  fi

  strict_flag="0"
  if [[ "$force_no_strict" == "1" ]]; then
    strict_flag="0"
  elif [[ -f "$repo_root/$plugin_dir/meta.json" ]]; then
    strict_flag="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("1" if d.get("strict_warnings", False) else "0")' "$repo_root/$plugin_dir/meta.json")"
  fi

  printf '%s\t%s\t%s\t%s\n' "$plugin_dir" "$sp_base" "$out_rel_repo" "$strict_flag" > "$manifest_file"
  {
    printf 'tools/sourcemod-1.12/spcomp64\n'
    printf 'tools/sourcemod-1.12/include\n'
    printf 'include\n'
    if [[ "$plugin_dir" == "." ]]; then
      printf '%s\n' "$sp_base"
    else
      printf '%s\n' "$plugin_dir"
    fi
  } > "$tar_list_file"
else
  external_out=""
  python3 - "$repo_root" "$category_filter" "$force_no_strict" "$manifest_file" "$tar_list_file" <<'PY'
import glob
import json
import os
import sys

repo_root, cat_filter, force_no_strict, manifest_path, tar_list_path = sys.argv[1:6]
if cat_filter == "anne-ai":
    patterns = [os.path.join(repo_root, "anne-ai", "plugins", "*", "meta.json")]
elif cat_filter:
    patterns = [os.path.join(repo_root, "plugins", cat_filter, "*", "meta.json")]
else:
    patterns = [
        os.path.join(repo_root, "plugins", "*", "*", "meta.json"),
        os.path.join(repo_root, "anne-ai", "plugins", "*", "meta.json"),
    ]
meta_files = []
for pat in patterns:
    meta_files.extend(sorted(glob.glob(pat)))
rows = []
plugin_dirs = set()

for mf in meta_files:
    with open(mf, encoding="utf-8") as fh:
        meta = json.load(fh)
    if meta.get("type", "plugin") != "plugin":
        continue
    pdir = os.path.relpath(os.path.dirname(mf), repo_root)
    strict = "0" if force_no_strict == "1" else ("1" if meta.get("strict_warnings", False) else "0")
    for entry in meta.get("entries", []):
        sp_rel = entry["sp"]
        smx_rel = entry.get("smx") or (os.path.splitext(sp_rel)[0] + ".smx")
        sp_full_rel = os.path.normpath(os.path.join(pdir, sp_rel))
        smx_full_rel = os.path.normpath(os.path.join(pdir, smx_rel))
        sp_dir = os.path.dirname(sp_full_rel)
        sp_name = os.path.basename(sp_full_rel)
        rows.append((sp_dir, sp_name, smx_full_rel, strict))
        plugin_dirs.add(pdir)

with open(manifest_path, "w", encoding="utf-8") as fh:
    for r in rows:
        fh.write("\t".join(r) + "\n")

with open(tar_list_path, "w", encoding="utf-8") as fh:
    fh.write("tools/sourcemod-1.12/spcomp64\n")
    fh.write("tools/sourcemod-1.12/include\n")
    fh.write("include\n")
    for d in sorted(plugin_dirs):
        fh.write(d + "\n")
PY
fi

task_count="$(wc -l < "$manifest_file" | tr -d '[:space:]')"
if [[ "$task_count" == "0" ]]; then
  echo "No SourcePawn plugin entries found to compile (0 tasks)." >&2
  exit 0
fi

chosen_backend="$(detect_backend)"
echo "[compile.sh] Compiling $task_count plugin(s) via backend '$chosen_backend' (jobs=$jobs)..." >&2

if [[ "$chosen_backend" == "local" ]]; then
  chmod +x "$repo_root/tools/sourcemod-1.12/spcomp64"
  export REPO_ROOT="$repo_root"
  export EXTERNAL_OUT="${external_out:-}"
  xargs -P "$jobs" -d "\n" -I {} bash -c '
    set -euo pipefail
    IFS=$'\''\t'\'' read -r pdir sp_file out_rel strict_flag <<< "$1"
    if [[ -n "${EXTERNAL_OUT:-}" && "$out_rel" == __external_out/* ]]; then
      out_path="$EXTERNAL_OUT"
    else
      out_path="$REPO_ROOT/$out_rel"
    fi
    mkdir -p "$(dirname "$out_path")"
    # Note: spcomp64 1.12.0.7263 -E overrides -w234 and turns stock halflife.inc(655)
    # CreateDialog deprecation into error 234. Suppress 234 & 217 via -w, and enforce
    # zero remaining warnings in post-check when strict_flag == 1.
    flags=(-w234 -w217 -v2)
    inc_args=(
      "-i$REPO_ROOT/$pdir"
      "-i$REPO_ROOT/include"
      "-i$REPO_ROOT/include/multicolors"
      "-i$REPO_ROOT/include/ripext"
      "-i$REPO_ROOT/tools/sourcemod-1.12/include"
    )
    if [[ -d "$REPO_ROOT/$pdir/include" ]]; then
      inc_args+=("-i$REPO_ROOT/$pdir/include")
    fi
    echo "  -> $pdir/$sp_file" >&2
    log_out="$(cd "$REPO_ROOT/$pdir" && "$REPO_ROOT/tools/sourcemod-1.12/spcomp64" "${flags[@]}" "${inc_args[@]}" "-o$out_path" "$sp_file" 2>&1)"
    printf "%s\n" "$log_out" >&2
    if [[ "$strict_flag" == "1" ]] && printf "%s\n" "$log_out" | grep -Eq " : warning [0-9]+:"; then
      echo "Error: Strict warning check failed for $pdir/$sp_file" >&2
      rm -f "$out_path"
      exit 1
    fi
  ' _ "{}" < "$manifest_file"
  echo "[compile.sh] Successfully compiled $task_count plugin(s)." >&2
  exit 0
fi

# Remote / Container execution: stream single input tarball, run parallel builds, stream back .smx tarball
cp "$manifest_file" "$tmp_local/__manifest.tsv"
stage_in="$tmp_local/in.tar"
COPYFILE_DISABLE=1 tar -C "$repo_root" -cf "$stage_in" -T "$tar_list_file"
COPYFILE_DISABLE=1 tar -C "$tmp_local" -rf "$stage_in" "__manifest.tsv"

remote_script='
set -euo pipefail
jobs="$1"
work="$(mktemp -d /tmp/sl4d2_spcomp.XXXXXX)"
out_stage="$work/__out"
mkdir -p "$out_stage"
trap "rm -rf \"$work\"" EXIT

tar xf - -C "$work" 2>/dev/null
chmod +x "$work/tools/sourcemod-1.12/spcomp64"

export WORK="$work"
export OUT_STAGE="$out_stage"

compile_one() {
  local line="$1"
  local pdir sp_file out_rel strict_flag
  IFS=$'\''\t'\'' read -r pdir sp_file out_rel strict_flag <<< "$line"
  mkdir -p "$OUT_STAGE/$(dirname "$out_rel")"
  local flags=(-w234 -w217 -v2)
  local inc_args=(
    "-i$WORK/$pdir"
    "-i$WORK/include"
    "-i$WORK/include/multicolors"
    "-i$WORK/include/ripext"
    "-i$WORK/tools/sourcemod-1.12/include"
  )
  if [[ -d "$WORK/$pdir/include" ]]; then
    inc_args+=("-i$WORK/$pdir/include")
  fi
  echo "  -> $pdir/$sp_file" >&2
  local log_out
  log_out="$(
    cd "$WORK/$pdir"
    "$WORK/tools/sourcemod-1.12/spcomp64" "${flags[@]}" "${inc_args[@]}" "-o$OUT_STAGE/$out_rel" "$sp_file" 2>&1
  )"
  printf "%s\n" "$log_out" >&2
  if [[ "$strict_flag" == "1" ]] && printf "%s\n" "$log_out" | grep -Eq " : warning [0-9]+:"; then
    echo "Error: Strict warning check failed for $pdir/$sp_file" >&2
    rm -f "$OUT_STAGE/$out_rel"
    return 1
  fi
}
export -f compile_one

xargs -P "$jobs" -d "\n" -I {} bash -c '\''compile_one "$1"'\'' _ "{}" < "$work/__manifest.tsv"

tar -C "$out_stage" -cf - .
'

out_tar="$tmp_local/out.tar"
case "$chosen_backend" in
  ssh)
    quoted_cmd="bash -c $(printf '%q' "$remote_script") _ $(printf '%q' "$jobs")"
    ssh -o BatchMode=yes "$ssh_host" "$quoted_cmd" < "$stage_in" > "$out_tar"
    ;;
  docker)
    docker run --rm -i --platform linux/amd64 ubuntu:22.04 bash -c "$remote_script" _ "$jobs" < "$stage_in" > "$out_tar"
    ;;
  docker-pve)
    docker --context pve run --rm -i --platform linux/amd64 ubuntu:22.04 bash -c "$remote_script" _ "$jobs" < "$stage_in" > "$out_tar"
    ;;
  *)
    echo "Error: Unsupported SPCOMP_BACKEND '$chosen_backend'" >&2
    exit 2
    ;;
esac

if [[ ! -s "$out_tar" ]]; then
  echo "Error: Remote compilation returned empty output archive." >&2
  exit 1
fi

extract_dir="$tmp_local/extracted"
mkdir -p "$extract_dir"
tar -C "$extract_dir" -xf "$out_tar"

while IFS=$'\t' read -r _pdir _sp_file out_rel _strict; do
  built_smx="$extract_dir/$out_rel"
  if [[ ! -s "$built_smx" ]]; then
    echo "Error: Expected compiled output missing: $out_rel" >&2
    exit 1
  fi
  chmod 644 "$built_smx"
  if [[ -n "${external_out:-}" && "$out_rel" == __external_out/* ]]; then
    mkdir -p "$(dirname "$external_out")"
    mv "$built_smx" "$external_out"
    echo "[compile.sh] Wrote $external_out" >&2
  else
    mkdir -p "$(dirname "$repo_root/$out_rel")"
    mv "$built_smx" "$repo_root/$out_rel"
    echo "[compile.sh] Wrote $repo_root/$out_rel" >&2
  fi
done < "$manifest_file"

echo "[compile.sh] Successfully compiled $task_count plugin(s)." >&2
