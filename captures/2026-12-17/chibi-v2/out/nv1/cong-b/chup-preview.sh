#!/usr/bin/env bash
set -euo pipefail

preview_dir=$(cd -- "$(dirname -- "$0")" && pwd)
project_dir=$(cd -- "$preview_dir/../../../../../.." && pwd)
godot_bin=${GODOT_BIN:-godot}
export PATH="$PATH:$HOME/.local/bin"
python3 "$preview_dir/ghep-preview.py"
capture_dir=$preview_dir
if [[ ${1:-} == --huong-a ]]; then
    python3 "$preview_dir/mau-khop-co.py" --render-a
    capture_dir="$preview_dir/huong-a"
fi
capture_data=$(mktemp -d)
trap 'rm -rf -- "$capture_data"' EXIT
export XDG_DATA_HOME="$capture_data" LIBGL_ALWAYS_SOFTWARE=1
xvfb-run -a -s '-screen 0 1920x1080x24 -nolisten tcp' \
    timeout 100 "$godot_bin" --display-driver x11 --audio-driver Dummy --path "$project_dir" \
    --script "$preview_dir/chup-nv1.gd" -- "$capture_dir"
