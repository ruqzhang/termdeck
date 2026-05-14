#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"

mkdir -p "$BIN_DIR"
install -m 0755 "$ROOT_DIR/bin/termdeck" "$BIN_DIR/termdeck"

printf 'Installed termdeck to %s\n' "$BIN_DIR/termdeck"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *)
    printf 'Add this to your shell profile if needed:\n'
    printf '  export PATH="%s:$PATH"\n' "$BIN_DIR"
    ;;
esac
