#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SOCKET="termdeck-smoke-$$"
export TERMDECK_TMUX="tmux -L $SOCKET -f /dev/null"

cleanup() {
  tmux -L "$SOCKET" kill-server >/dev/null 2>&1 || true
}
trap cleanup EXIT

"$ROOT_DIR/bin/termdeck" start smoke --layout grid --no-attach \
  --task 'One|.|printf one' \
  --task 'Two|.|printf two'

pane_count="$($TERMDECK_TMUX list-panes -t smoke:0 | wc -l | tr -d ' ')"
[ "$pane_count" = "4" ] || {
  printf 'expected 4 panes, got %s\n' "$pane_count" >&2
  exit 1
}

summaries="$("$ROOT_DIR/bin/termdeck" list smoke)"
printf '%s\n' "$summaries" | grep 'One' >/dev/null
printf '%s\n' "$summaries" | grep 'Two' >/dev/null

"$ROOT_DIR/bin/termdeck" layout smoke v2
"$ROOT_DIR/bin/termdeck" summary --target smoke:0.1 'Updated'
"$ROOT_DIR/bin/termdeck" list smoke | grep 'Updated' >/dev/null

"$ROOT_DIR/bin/termdeck" kill smoke
printf 'smoke ok\n'
