#!/usr/bin/env sh
# Chạy một kịch bản chụp Godot trên màn hình ảo riêng (docs/workflow/screenshots.md).
# Ảnh ra captures/<ngày>/ theo mặc định: thư mục tạm, không commit. Đưa ảnh cần giữ vào kho bằng
#   python3 -I tools/screenshots.py add <ảnh> <mã-task>/<chủ-đề>/<NN>-<mô-tả>-<rộng>.png --type <loại> --doc <tài-liệu>
#
# Dùng: tools/capture-script.sh res://tools/captures/<kịch-bản>.gd [thư-mục-ra]
# Biến môi trường: GODOT_BIN (mặc định godot), SKYLINE_XVFB (gốc gói Xvfb giải nén, khi máy không cài xvfb).
set -eu

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    printf 'Usage: %s res://tools/captures/<script>.gd [output-dir]\n' "$0" >&2
    exit 2
fi

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
out_dir=${2:-"$project_dir/captures/$(date +%F)"}
mkdir -p "$out_dir"
out_dir=$(CDPATH= cd -- "$out_dir" && pwd)

xvfb_server_args='-screen 0 1920x1080x24 -nolisten tcp'
if [ -n "${SKYLINE_XVFB:-}" ]; then
    PATH="$SKYLINE_XVFB/usr/bin:$PATH"
    xvfb_server_args="$xvfb_server_args -xkbdir $SKYLINE_XVFB/usr/share/X11/xkb"
    export PATH
fi

godot_bin=${GODOT_BIN:-godot}
for program in xvfb-run Xvfb xauth timeout "$godot_bin"; do
    if ! command -v "$program" >/dev/null 2>&1; then
        printf 'Missing capture dependency: %s\n' "$program" >&2
        exit 1
    fi
done

capture_data=$(mktemp -d)
trap 'rm -rf -- "$capture_data"' EXIT
XDG_DATA_HOME="$capture_data" LIBGL_ALWAYS_SOFTWARE=1 \
    xvfb-run -a -s "$xvfb_server_args" \
    timeout "${CAPTURE_TIMEOUT:-240}s" "$godot_bin" --display-driver x11 --audio-driver Dummy \
    --path "$project_dir" --script "$1" -- "$out_dir"
printf 'Ảnh ở %s\n' "$out_dir"
