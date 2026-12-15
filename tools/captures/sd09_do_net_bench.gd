extends SceneTree
## SD-09 map sharpness: time to cut the gate B holes into each image map's art (median of 5 runs, headless): cost on
## the main thread, then time until the cut is on screen (worker included). The 1× code has no finish_cuts: only on 2×.
## Run: godot --headless --path . --script res://tools/captures/sd09_do_net_bench.gd
const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Art = preload("res://battle/image_map_art.gd")
const HOLES := {
	Maps.Id.SKYTRAIN: [Vector4(719, 482, 25, 0), Vector4(624, 570, 17, 0), Vector4(761, 520, 28, 24),
		Vector4(1091, 610, 25, 0), Vector4(1122, 610, 25, 0)],
	Maps.Id.WIND_TEMPLE: [Vector4(800, 444, 25, 0), Vector4(792, 617, 17, 0), Vector4(779.19, 626.64, 25, 0),
		Vector4(877, 624, 25, 0), Vector4(892.1, 642.33, 39, 0), Vector4(1062, 540, 28, 24)],
}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	for map_id: Maps.Id in HOLES:
		var runs: Array = []
		for run in 5:
			var rules := Rules.new(1, map_id, false, true)
			var art: Art = Art.new()
			art.map_id = map_id
			get_root().add_child(art)
			await process_frame
			art.match_state = rules
			art.finish_cuts()
			var times: Array[float] = []
			var waits: Array[float] = []
			for hole: Vector4 in HOLES[map_id]:
				rules._cut_platform(Vector2(hole.x, hole.y), hole.z, hole.w)
				var started := Time.get_ticks_usec()
				art._sync_craters()
				times.append((Time.get_ticks_usec() - started) / 1000.0)
				art.finish_cuts()
				waits.append((Time.get_ticks_usec() - started) / 1000.0)
			runs.append(times + waits)
			art.free()
		var line: Array[String] = []
		for index in HOLES[map_id].size() * 2:
			var column: Array = runs.map(func(times): return times[index])
			column.sort()
			line.append("%.1f" % column[2])
		var count: int = HOLES[map_id].size()
		print("map %d ms per hole (median), main thread: %s · until shown: %s" % [map_id,
			", ".join(line.slice(0, count)), ", ".join(line.slice(count))])
	quit()
