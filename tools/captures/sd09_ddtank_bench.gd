extends SceneTree

## SD-09 research: load a DDTank41 map converted by tools/ddtank_map.py into MatchRules as Rect2
## terrain, then time walking, ground contact, shots and aim search against the Rainbow baseline.
## godot --headless --path . --script res://tools/captures/sd09_ddtank_bench.gd -- [--rules=res://...] <terrain.json>... <out.json>
## --rules points at a copy of match_rules.gd built for a larger field (made by sd09_big_field.sh);
## the Rainbow baseline always uses the real rules. Spawns sit at 1/4 and 3/4 of the field width, on
## the highest surface below half the field height.

const Maps = preload("res://battle/duel_map.gd")
const BaseRules = preload("res://battle/match_rules.gd")
const SHOTS := 24
const CRATER := 28.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var rules_script: GDScript = BaseRules
	if args[0].begins_with("--rules="):
		rules_script = load(args[0].trim_prefix("--rules="))
		args = args.slice(1)
	var out_path: String = args[-1]
	var report := {"baseline": _bench(BaseRules, "rainbow", [])}
	report.baseline.field = [BaseRules.WIDTH, Maps.HEIGHT]
	for path in args.slice(0, -1):
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		var shapes: Array = []
		for layer in ["fore", "dead"]:
			for r in data.get(layer, []):
				shapes.append(Rect2(r[0], r[1], r[2], r[3]))
		var result := _bench(rules_script, path, shapes)
		result.field = [rules_script.WIDTH, rules_script.Maps.HEIGHT]
		report[path.get_file().get_basename()] = result
	var file := FileAccess.open(out_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  "))
	print(JSON.stringify(report, "  ").left(4000))
	quit()


func _new_rules(rules_script: GDScript, shapes: Array) -> Object:
	var rules: Object = rules_script.new(1, Maps.Id.RAINBOW)
	if not shapes.is_empty():
		rules.terrain = shapes
		var width: float = rules_script.WIDTH
		for seat in 2:
			var x := width * (0.25 if seat == 0 else 0.75)
			rules.feet[seat] = Vector2(x, rules._ground_below(x, rules_script.Maps.HEIGHT / 2.0))
	rules.active = 0
	rules.facing[0] = 1.0
	rules.stamina[0] = 100000
	# Default weapons dig nothing; use a mid catalog crater so shots change the terrain.
	rules.weapons[0].crater = CRATER
	return rules


func _bench(rules_script: GDScript, label: String, shapes: Array) -> Dictionary:
	var rules := _new_rules(rules_script, shapes)
	var walk_steps := int(rules_script.WIDTH) + 200
	var result := {"label": label, "rects": rules.terrain.size(), "spawn": [rules.feet[0], rules.feet[1]]}

	# Walk right from the left spawn, then back left; keep the trail and where it stopped.
	var trail: Array = []
	var blocked: Array = []
	var walk_usec := 0
	var walk_max := 0
	var contact_usec := 0
	var tilted := 0
	var moves := 0
	for direction in [1, -1]:
		for step in walk_steps:
			var before: Vector2 = rules.feet[0]
			var t := Time.get_ticks_usec()
			rules.move_active(direction)
			var spent := Time.get_ticks_usec() - t
			walk_usec += spent
			walk_max = maxi(walk_max, spent)
			moves += 1
			t = Time.get_ticks_usec()
			var contact: Transform2D = rules.ground_contact(0)
			contact_usec += Time.get_ticks_usec() - t
			if not is_zero_approx(contact.get_rotation()):
				tilted += 1
			if rules.feet[0] == before:
				blocked.append([before.x, before.y, direction])
				break
			trail.append([rules.feet[0].x, rules.feet[0].y])
	rules.take_events()
	result.walk = {"moves": moves, "avg_usec": walk_usec / maxi(1, moves), "max_usec": walk_max,
		"contact_avg_usec": contact_usec / maxi(1, moves), "tilted_steps": tilted,
		"blocked_at": blocked, "trail": trail}

	# Aim search (used by the aim helper) on the fresh map.
	rules = _new_rules(rules_script, shapes)
	var t := Time.get_ticks_usec()
	var solution: Dictionary = rules.find_aim_solution(45.0)
	result.aim_search_usec = Time.get_ticks_usec() - t
	result.aim_found = not solution.is_empty()

	# Shots: a sweep of angles and powers from seat 0, each run tick by tick like the arena does.
	var tick_max := 0
	var tick_total := 0
	var ticks := 0
	var craters := 0
	for shot in SHOTS:
		rules.health = rules.max_hp.duplicate()
		rules.active = 0
		rules.facing[0] = 1.0
		rules.phase = rules_script.Phase.AIM
		rules.fire(25.0 + float(shot % 6) * 9.0, 0.45 + float(shot / 6) * 0.12)
		while rules.phase == rules_script.Phase.FLIGHT:
			t = Time.get_ticks_usec()
			var moved: bool = rules.advance_shot()
			if not moved and rules.settle_hold:
				rules.finish_settle()
			var spent := Time.get_ticks_usec() - t
			tick_total += spent
			tick_max = maxi(tick_max, spent)
			ticks += 1
			if ticks > 200000:
				break
		craters = rules.craters.size()
		rules.take_events()
	result.shots = {"count": SHOTS, "ticks": ticks, "avg_tick_usec": tick_total / maxi(1, ticks),
		"max_tick_usec": tick_max, "craters": craters, "rects_after": rules.terrain.size()}
	return result
