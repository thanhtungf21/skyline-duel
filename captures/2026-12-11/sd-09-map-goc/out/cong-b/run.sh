#!/usr/bin/env bash
# Run from anywhere. When Xvfb comes from an unpacked package, set SKYLINE_XVFB.
set -euo pipefail

shared="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd -- "$shared/../../../../.."
base="captures/2026-12-11/sd-09-map-goc/out"

if [[ $# -eq 0 ]]; then
    set -- skytrain wind-temple
fi

for map in "$@"; do
    case "$map" in
        skytrain | wind-temple) ;;
        *) printf 'Sân không hợp lệ %s\n' "$map" >&2; exit 2 ;;
    esac
    out="$base/$map/codex/b"
    "${GODOT_BIN:-godot}" --headless --disable-crash-handler --log-file "$out/bench.log" \
        --path . --script "res://$base/cong-b/bench.gd" -- "$out"
    LP_NUM_THREADS="${LP_NUM_THREADS:-4}" tools/capture-script.sh "res://$base/cong-b/capture.gd" "$out"
    python3 "$base/cong-b/finish.py" "$out"
    python3 tools/compress_images.py "$out"/*.png
done
