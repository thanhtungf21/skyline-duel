#!/usr/bin/env bash
set -euo pipefail

here=$(cd -- "$(dirname -- "$0")" && pwd)
project=$(cd -- "$here/../../../../../.." && pwd)
data=$(mktemp -d)
trap 'rmdir --ignore-fail-on-non-empty "$data"' EXIT
export XDG_DATA_HOME="$data" LIBGL_ALWAYS_SOFTWARE=1
export PATH="$PATH:$HOME/.local/bin"
xvfb-run -a -s '-screen 0 1920x1080x24 -nolisten tcp' \
    timeout 60 "$HOME/.local/bin/godot" --display-driver x11 --audio-driver Dummy --path "$project" \
    --script "$here/chup-tich-hop.gd" -- "$here/tich-hop"
