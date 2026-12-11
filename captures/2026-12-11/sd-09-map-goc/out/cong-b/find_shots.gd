extends SceneTree

const Setup = preload("setup.gd")
const Rules = Setup.Rules


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var rules := Setup.fresh(args[0])
	var plan: Array = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
	for shot: Dictionary in plan:
		if rules.phase != Rules.Phase.AIM:
			push_error("Sequence ended before " + shot.label)
			quit(1)
			return
		var seat := rules.active
		Setup.prepare(rules, shot)
		if not shot.has("angle"):
			var pick := _closest(rules, shot)
			if pick.is_empty():
				push_error("No impact for " + shot.label)
				quit(1)
				return
			shot.merge(pick, true)
		shot.seat = seat
		rules.fire(shot.angle, shot.power / 100.0)
		while rules.phase == Rules.Phase.FLIGHT:
			rules.advance_shot()
		for event in rules.take_events():
			if event.type == "blast":
				var p: Vector2 = event.point
				shot.impact = [p.x, p.y]
				shot.lost = Array(event.lost)
				shot.cut = event.terrain_hit
			elif event.type == "fall":
				print("  fall ", event)
		print(shot, " feet ", rules.feet, " HP ", rules.health, " winner ", rules.winner)
	if args.size() > 2:
		var out := FileAccess.open(args[2], FileAccess.WRITE)
		out.store_string(JSON.stringify(plan, "  ", false) + "\n")
	quit()


func _closest(rules: Rules, shot: Dictionary) -> Dictionary:
	var buckets := rules._aim_terrain_buckets()
	var bodies := rules._fighter_inverses()
	var start := rules.muzzle()
	var acceleration := Vector2(rules.wind * Rules.WIND_ACCELERATION, Rules.GRAVITY)
	var want := Vector2(shot.target[0], shot.target[1])
	var best := {}
	var distance := INF
	for angle in range(ceili(rules.min_angle()), floori(rules.max_angle()) + 1):
		for power in range(shot.get("min_power", 1) * 4, 401):
			var speed := Rules.launch_speed(power / 400.0)
			var velocity := Rules._launch_velocity(angle, speed, rules.facing[rules.active])
			var point := rules._aim_impact(start, velocity, acceleration, buckets, bodies)
			if not point.is_finite():
				continue
			var score := point.distance_squared_to(want) + absf(angle - 45.0) * 0.0001
			if score < distance:
				distance = score
				best = {"angle": angle, "power": power / 4.0}
	return best
