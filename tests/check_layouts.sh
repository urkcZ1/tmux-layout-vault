#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/layouts.sh
source "${repo_root}/lib/layouts.sh"

fail() { printf 'not ok: %s\n' "$*" >&2; exit 1; }
pass() { printf 'ok: %s\n' "$*"; }

layouts=$(list_layouts)
printf '%s\n' "$layouts" | grep -qx 'base' || fail "base layout missing"
printf '%s\n' "$layouts" | grep -qx 'eval' || fail "eval layout missing"
pass "lists layouts"

rows=$(parse_layout base)
row_count=$(printf '%s\n' "$rows" | awk 'NF { count++ } END { print count + 0 }')
[ "$row_count" -ge 1 ] || fail "base has no windows"
printf '%s\n' "$rows" | cut -f4 | grep -q 'SHELL' || fail "base command missing"
pass "parses base"

if validate_layout_name '../base' 2>/dev/null; then
  fail "path traversal accepted"
fi
pass "rejects traversal"

plan=$(bash "${repo_root}/bin/tmux-up" --layout base --dry-run)
printf '%s\n' "$plan" | grep -q 'tmux new-session -d -s' || fail "dry-run missing new-session"
printf '%s\n' "$plan" | grep -q 'tmux attach -t' || fail "dry-run missing attach"
pass "builds dry-run plan"

if bash "${repo_root}/bin/tmux-up" --layout base --session 'bad name' --dry-run 2>/dev/null; then
  fail "invalid session accepted"
fi
pass "rejects invalid session"
