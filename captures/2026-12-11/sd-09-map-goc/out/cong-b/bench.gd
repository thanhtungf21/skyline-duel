extends SceneTree

const Setup = preload("setup.gd")
const Base = Setup.Base
const Art = preload("terrain_art.gd")
const SAMPLES := 24


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	var folder := out.path_join("../a/lop")
	var temple := out.simplify_path().contains("/wind-temple/")
	var rules := Setup.fresh(folder)
	var art := Art.new(folder, temple, false)
	var baseline := Base.new(1, Base.Maps.Id.RAINBOW, false, true, 0, 0,
		[Setup.profile(Setup.WEAPONS[0]), Setup.profile(Setup.WEAPONS[1])])
	var report := {"units": "ms", "engine": Engine.get_version_info().string,
		"preview": _measure(rules, art), "rainbow": _measure(baseline, null)}
	var file := FileAccess.open(out.path_join("physics.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  ", false) + "\n")
	quit()


func _measure(rules: Base, art: Art) -> Dictionary:
	var original := rules.terrain.duplicate()
	var spawns := rules.feet.duplicate()
	var walk: Array[float] = []
	var ticks: Array[float] = []
	var lanes_max := 0
	var cut_law: Array[float] = []
	var cut_art: Array[float] = []
	var aim: Array[float] = []
	var walking := []
	var fairness := []
	for seat in 2:
		rules.active = seat
		rules.wind = 0.0
		rules.facing[seat] = 1.0 if seat == 0 else -1.0
		var start := Time.get_ticks_usec()
		var solution := rules.find_aim_solution(45.0)
		aim.append(_ms(start))
		var direct := _direct_power(rules)
		fairness.append({"seat": seat + 1, "power_at_45_degrees": direct, "admin_found": not solution.is_empty()})
		rules.stamina[seat] = 100000
		rules.walked = 0.0
		rules.walk_spent = 0
		for _step in 900:
			var before := rules.feet[seat]
			start = Time.get_ticks_usec()
			rules.move_active(int(rules.facing[seat]))
			var took := _ms(start)
			var moved := absf(rules.feet[seat].x - before.x)
			if moved <= 0.0:
				break
			walk.append(took / moved)
		walking.append({"seat": seat + 1, "x": rules.feet[seat].x, "y": rules.feet[seat].y})
		rules.feet = spawns.duplicate()
	# Reset each sample so that both maps see equally dense terrain at the start.
	for shot in range(SAMPLES):
		_reset(rules, original, spawns)
		var angle := 25.0 + (shot % 6) * 8.0
		var power := 0.16 + (shot / 6) * 0.11
		if shot % 3 == 1:
			assert(rules.toggle_item(Base.Item.TRIPLE))
		elif shot % 3 == 2:
			assert(rules.toggle_item(Base.Item.NUCLEAR))
		rules.fire(angle, power)
		while rules.phase == Base.Phase.FLIGHT:
			lanes_max = maxi(lanes_max, rules.flights.size())
			var start := Time.get_ticks_usec()
			if rules.advance_shot():
				ticks.append(_ms(start))
		rules.take_events()
	var hard_original := PackedByteArray()
	if art != null:
		hard_original = art.hard.get_data()
	for index in range(SAMPLES):
		_reset(rules, original, spawns)
		if art != null:
			art.soil = art.soil_initial.duplicate()
		var x := 160.0 + index * 48.0
		var y: float = rules._ground_below(x, 0.0)
		var radius := 39.0 if index % 2 == 0 else 28.0
		var depth := 0.0 if index % 2 == 0 else 24.0
		if not is_finite(y):
			continue
		# Every fourth circular sample crosses the immutable layer.
		if index % 4 == 0:
			y += 64.0
			if rules is Setup.Rules:
				for r: Rect2 in rules.indestructible:
					if r.position.x <= x and x < r.end.x:
						y = r.position.y
						break
		var point := Vector2(x, y)
		var before := Time.get_ticks_usec()
		rules._cut_platform(point, radius, depth)
		cut_law.append(_ms(before))
		if art != null:
			before = Time.get_ticks_usec()
			art.cut({"point": point, "crater": radius, "crater_depth": depth})
			cut_art.append(_ms(before))
			for r: Rect2 in rules.indestructible:
				assert(r in rules.terrain, "Lost an indestructible Rect2")
	return {"terrain_rects": original.size(), "walk_per_px": _stats(walk),
		"projectile_tick": _stats(ticks), "simultaneous_projectiles_max": lanes_max, "terrain_cut_rules": _stats(cut_law),
		"terrain_cut_image_cpu_no_upload": _stats(cut_art), "admin_search": _stats(aim),
		"walk_to": walking, "fairness": fairness,
		"indestructible_pixels_unchanged": art == null or hard_original == art.hard.get_data()}


func _direct_power(rules: Base) -> int:
	var best := -1
	var score := 0.0
	for power in range(101):
		var p: Vector2 = rules.aim_path(45.0, power / 100.0).impact
		if p.is_finite() and rules._falloff(p, 1 - rules.active) > score:
			score = rules._falloff(p, 1 - rules.active)
			best = power
	return best


func _reset(rules: Base, source: Array, spawns: PackedVector2Array) -> void:
	rules.terrain = source.duplicate()
	rules.feet = spawns.duplicate()
	rules.fallen = [false, false]
	rules.health = rules.max_hp.duplicate()
	rules.active = 0
	rules.phase = Base.Phase.AIM
	rules.wind = 0.0
	rules.facing[0] = 1.0
	rules.facing[1] = -1.0
	rules.stamina = PackedInt32Array([rules.stamina_cap(0), rules.stamina_cap(1)])
	rules.walked = 0.0
	rules.walk_spent = 0
	rules.craters.clear()
	rules.item_charges[0] = Base.ITEM_CHARGES.duplicate()
	rules.take_events()


func _ms(start: int) -> float:
	return (Time.get_ticks_usec() - start) / 1000.0


func _stats(values: Array[float]) -> Dictionary:
	if values.is_empty():
		return {}
	var sum := 0.0
	for v in values:
		sum += v
	return {"samples": values.size(), "avg": sum / values.size(), "max": values.max()}
