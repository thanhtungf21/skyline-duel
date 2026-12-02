#!/usr/bin/env sh
# Render the layered rig review sheet (every item and pose) to a PNG on a virtual screen.
# Usage: tools/capture-avatar-sheet.sh /absolute/path/to/sheet.png
set -eu

if [ "$#" -ne 1 ]; then
    printf 'Usage: %s /absolute/path/to/sheet.png\n' "$0" >&2
    exit 2
fi

godot_bin=${GODOT_BIN:-godot}
project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
capture_data=$(mktemp -d)
trap 'rm -rf -- "$capture_data"' EXIT
XDG_DATA_HOME="$capture_data" LIBGL_ALWAYS_SOFTWARE=1 \
    xvfb-run -a -s '-screen 0 1700x1100x24 -nolisten tcp' \
    timeout 30s "$godot_bin" --display-driver x11 --audio-driver Dummy \
    --path "$project_dir" --script res://tools/capture_avatar_sheet.gd -- "$1"
