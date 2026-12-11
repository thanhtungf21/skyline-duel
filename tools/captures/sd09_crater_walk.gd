extends SceneTree

## SD-09 research: walk a fighter into a crater on the Rainbow arch and report whether it drops in
## and climbs out with the current MAX_CLIMB. Crater kinds: round r=28, round r=40, Lu Gạch trapezoid.
## godot --headless --path . --script res://tools/captures/sd09_crater_walk.gd -- <out.json>

const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")
const CASES := [
	{"name": "tron-r28", "radius": 28.0, "depth": 0.0},
	{"name": "tron-r40", "radius": 40.0, "depth": 0.0},
	{"name": "thang-lu-gach", "radius": 28.0, "depth": 24.0},
	{"name": "tron-r12", "radius": 12.0, "depth": 0.0},
]
const OFFSET := 70.0
const STEPS := 220


func _initialize() -> void:
	var report := {"max_climb": Rules.MAX_CLIMB, "cases": []}
	for spec in CASES:
		var rules := Rules.new(1, Maps.Id.RAINBOW)
		rules.active = 0
		rules.facing[0] = 1.0
		rules.stamina[0] = 100000
		var start := rules.feet[0]
		var centre := Vector2(start.x + OFFSET, Maps.rainbow_column_top(start.x + OFFSET))
		rules._cut_platform(centre, spec.radius, spec.depth)
		rules.take_events()
		var trail: Array = []
		var lowest := start.y
		var stop := ""
		for step in STEPS:
			var before := rules.feet[0]
			rules.move_active(1)
			if rules.feet[0] == before:
				stop = "kẹt tại x=%.0f y=%.0f" % [before.x, before.y]
				break
			trail.append([rules.feet[0].x, rules.feet[0].y])
			lowest = maxf(lowest, rules.feet[0].y)
		var falls := rules.take_events().filter(func(e): return e.type == "fall").size()
		report.cases.append({"name": spec.name, "start": [start.x, start.y], "centre": [centre.x, centre.y],
			"dropped_px": lowest - start.y, "falls": falls, "stop": stop if stop != "" else "đi qua",
			"end": [rules.feet[0].x, rules.feet[0].y], "trail": trail,
			"terrain": rules.terrain.map(func(r): return [r.position.x, r.position.y, r.size.x, r.size.y])})
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_string(JSON.stringify(report))
	for c in report.cases:
		print("%s: rơi %.0f px, %d lần rơi, %s" % [c.name, c.dropped_px, c.falls, c.stop])
	quit()
