# shellcheck shell=bash

layout_root() {
  local script_dir
  script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
  cd -- "${script_dir}/.." && pwd
}

die() {
  printf 'tmux-up: %s\n' "$*" >&2
  exit 1
}

require_file() {
  [ -f "$1" ] || die "missing file: $1"
}

list_layouts() {
  local dir
  dir="$(layout_root)/layouts"
  [ -d "$dir" ] || die "missing layouts directory: $dir"
  find "$dir" -maxdepth 1 -type f -name '*.yaml' -print |
    sed 's#.*/##; s#\.yaml$##' | sort
}

validate_layout_name() {
  case "$1" in
    ''|*[!a-z0-9_-]*) die "invalid layout name: $1" ;;
  esac
  [ -f "$(layout_root)/layouts/$1.yaml" ] || die "unknown layout: $1"
}

parse_layout() {
  local layout file
  layout="$1"
  validate_layout_name "$layout"
  file="$(layout_root)/layouts/$layout.yaml"
  require_file "$file"
  python3 - "$file" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, encoding="utf-8") as handle:
    data = json.load(handle)

if data.get("version") != 1:
    raise SystemExit("unsupported layout version")
if not isinstance(data.get("session"), str) or not data["session"]:
    raise SystemExit("layout needs a session name")
windows = data.get("windows")
if not isinstance(windows, list) or not windows:
    raise SystemExit("layout needs at least one window")
for index, window in enumerate(windows):
    if not isinstance(window, dict):
        raise SystemExit("window entries must be objects")
    name = window.get("name")
    command = window.get("command", "")
    if not isinstance(name, str) or not name:
        raise SystemExit("window needs a name")
    if not isinstance(command, str):
        raise SystemExit("window command must be a string")
    print(f"{data['session']}\t{index}\t{name}\t{command}")
PY
}
