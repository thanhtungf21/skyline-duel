#!/usr/bin/env sh
set -eu

if [ "$#" -ne 2 ]; then
    printf 'Usage: %s res://path/to/scene.tscn /absolute/path/to/image.png\n' "$0" >&2
    exit 2
fi

case "$2" in
    /*.png) ;;
    *) printf 'Output must be an absolute .png path.\n' >&2; exit 2 ;;
esac

godot_bin=${GODOT_BIN:-godot}
for program in xvfb-run Xvfb xauth timeout "$godot_bin"; do
    if ! command -v "$program" >/dev/null 2>&1; then
        printf 'Missing capture dependency: %s\n' "$program" >&2
        exit 1
    fi
done

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
capture_data=$(mktemp -d)
trap 'rm -rf -- "$capture_data"' EXIT
XDG_DATA_HOME="$capture_data" LIBGL_ALWAYS_SOFTWARE=1 \
    xvfb-run -a -s '-screen 0 1920x1080x24 -nolisten tcp' \
    timeout 30s "$godot_bin" --display-driver x11 --audio-driver Dummy \
    --path "$project_dir" --script res://tools/capture_ui.gd -- "$@"
