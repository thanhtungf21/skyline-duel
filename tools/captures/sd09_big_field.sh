#!/usr/bin/env bash
# SD-09 research: copy battle/duel_map.gd and battle/match_rules.gd into tools/captures/sd09_tmp/ with a
# larger field (WIDTH x HEIGHT), so sd09_ddtank_bench.gd can load a DDTank41 map at its own size.
# The game code is not touched. Usage: tools/captures/sd09_big_field.sh 2430 1134
set -euo pipefail
cd "$(dirname "$0")/../.."
w=$1 h=$2 out=tools/captures/sd09_tmp
mkdir -p "$out"
sed -e "s/^const WIDTH := 1440.0/const WIDTH := ${w}.0/" -e "s/^const HEIGHT := 810.0/const HEIGHT := ${h}.0/" \
  battle/duel_map.gd > "$out/duel_map.gd"
sed -e "s#preload(\"res://battle/duel_map.gd\")#preload(\"res://$out/duel_map.gd\")#" \
  battle/match_rules.gd > "$out/match_rules.gd"
grep -q "const WIDTH := ${w}.0" "$out/duel_map.gd"
grep -q "res://$out/duel_map.gd" "$out/match_rules.gd"
echo "$out/match_rules.gd"
