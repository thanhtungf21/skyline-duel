extends SceneTree

## Đoàn Tàu Mây cổng A: đo lối chơi của một hướng bố cục bằng MatchRules thật (sân 1440 x 810, D1).
## godot --headless --path . --script res://captures/2026-12-11/sd-09-map-goc/out/skytrain/codex/a/do-luot.gd -- <thư-mục-hướng>
## Đọc terrain.json (sinh từ ảnh bởi alpha_to_terrain.py) và bo-cuc.json, ghi do-luot.json cạnh đó.
## Bản thử: luật khoét cả đất bất hoại; các ca khoét đặt xa đệm mây nên không chạm phần đó.

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const WINDS := [0.0, 4.0, -4.0]  # 4.0 là gió mạnh nhất (40 phần mười); dấu theo hướng bắn của người bắn
const CRATER := 28.0


func _initialize() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("terrain.json")))
	var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("bo-cuc.json")))
	var shapes: Array = []
	for layer in ["fore", "dead"]:
		for r in data[layer]:
			shapes.append(Rect2(r[0], r[1], r[2], r[3]))
	var report := {"rects": shapes.size(), "spawns": [], "shots": {}, "walk": [], "craters": []}

	var rules := _fresh(shapes, layout)
	report.spawns = [[rules.feet[0].x, rules.feet[0].y], [rules.feet[1].x, rules.feet[1].y]]

	# Bắn: mỗi phía, mỗi gió, góc 15..80 bước 5, lực 0..100%.
	for wind in WINDS:
		var per_seat := []
		for seat in 2:
			rules = _fresh(shapes, layout)
			rules.active = seat
			rules.wind = wind * rules.facing[seat]
			var buckets: Array[Array] = rules._aim_terrain_buckets()
			var inverses: Array[Transform2D] = rules._fighter_inverses()
			var accel := Vector2(rules.wind * Rules.WIND_ACCELERATION, Rules.GRAVITY)
			var angles := {}
			for angle in range(15, 81, 5):
				var hits := []
				var best := -1
				var best_falloff := 0.0
				var samples := []
				for percent in 101:
					var trace: Array[Vector2] = [rules.muzzle()]
					var launch: Vector2 = Rules._launch_velocity(float(angle), Rules.launch_speed(percent / 100.0), rules.facing[seat])
					var impact: Vector2 = rules._aim_impact(rules.muzzle(), launch, accel, buckets, inverses, trace)
					var kind := "out"
					var at: Vector2 = trace[-1]
					if impact.is_finite():
						at = impact
						var falloff: float = rules._falloff(impact, 1 - seat)
						if falloff > 0.0:
							kind = "hit"
							hits.append(percent)
							if falloff > best_falloff:
								best_falloff = falloff
								best = percent
						elif rules._falloff(impact, seat) > 0.0:
							kind = "self"
						else:
							kind = "terrain"
					samples.append([percent, kind, roundf(at.x), roundf(at.y)])
				angles[str(angle)] = {"hits": hits, "best": best, "samples": samples}
			per_seat.append(angles)
		report.shots[str(wind)] = per_seat

	# Quỹ đạo mẫu ở gió 0, góc 45: trúng thẳng, chạm vật chắn, thiếu lực rơi khe hoặc chạm toa gần.
	report.paths = []
	var a45: Array = report.shots["0.0"]
	for seat in 2:
		rules = _fresh(shapes, layout)
		rules.active = seat
		rules.wind = 0.0
		var s: Dictionary = a45[seat]["45"]
		var picks := {"trúng": s.best}
		var block := -1
		var short := -1
		for sample in s.samples:
			var x: float = sample[2]
			if block < 0 and sample[1] == "terrain" and absf(x - 720.0) < 130.0 and sample[3] < rules.feet[seat].y - 4.0:
				block = sample[0]
			if sample[1] == "out" and sample[3] > 800.0:
				short = sample[0]
		picks["chắn"] = block
		picks["khe"] = short
		for label in picks:
			if picks[label] < 0:
				continue
			var path: Dictionary = rules.aim_path(45.0, picks[label] / 100.0)
			var pts := []
			for q: Vector2 in path.path:
				pts.append([roundf(q.x), roundf(q.y)])
			report.paths.append({"seat": seat, "label": label, "percent": picks[label], "points": pts})

	# Đi bộ: từ điểm đứng về phía giữa sân, tới x giữa hoặc khi bị chặn.
	for seat in 2:
		rules = _fresh(shapes, layout)
		rules.active = seat
		rules.stamina[seat] = 100000
		var direction := 1 if seat == 0 else -1
		var trail := []
		var blocked = null
		var start: Vector2 = rules.feet[seat]
		for step in 2000:
			var before: Vector2 = rules.feet[seat]
			rules.move_active(direction)
			if rules.feet[seat] == before:
				blocked = [before.x, before.y]
				break
			if step % 4 == 0:
				trail.append([rules.feet[seat].x, rules.feet[seat].y])
			if (direction > 0 and rules.feet[seat].x >= 720.0) or (direction < 0 and rules.feet[seat].x <= 720.0):
				break
		report.walk.append({"seat": seat, "from": [start.x, start.y], "to": [rules.feet[seat].x, rules.feet[seat].y],
			"walked": rules.walked, "stamina_spent": rules.walk_spent, "blocked": blocked, "trail": trail})

	# Ba ca khoét gần khe nối gần giữa sân nhất, phía người thứ hai (bên phải).
	var gaps: Array = layout.gaps
	var gap: Array = gaps[0]
	for g in gaps:
		if g[0] >= 720 and (gap[0] < 720 or g[0] < gap[0]):
			gap = g
	var stand_x: float = gap[1] + 18.0  # mép trái toa bên phải khe
	var cases := [
		{"label": "hố r28 tâm trên mép khe, người đứng sát mép", "points": [Vector2(gap[1] + 2.0, 0.0)]},
		{"label": "hố r28 ngay dưới chân", "points": [Vector2(stand_x, 0.0)]},
		{"label": "hai hố r28 liền nhau ở mép khe", "points": [Vector2(gap[1] + 2.0, 0.0), Vector2(gap[1] + 30.0, 0.0)]},
	]
	for c in cases:
		rules = _fresh(shapes, layout)
		var roof: float = rules._ground_below(stand_x, 0.0)
		rules.feet[1] = Vector2(stand_x, roof)
		rules.take_events()
		for p: Vector2 in c.points:
			rules._cut_platform(Vector2(p.x, roof), CRATER)
		var falls := []
		for e in rules.take_events():
			if e.type == "fall":
				falls.append({"player": e.player, "to": [e.to.x, e.to.y], "out": e.out})
		report.craters.append({"label": c.label, "gap": gap, "stand": [stand_x, roof], "falls": falls,
			"fallen": rules.fallen[1], "feet": [rules.feet[1].x, rules.feet[1].y]})

	var file := FileAccess.open(dir.path_join("do-luot.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report))
	print("ok ", dir, " rects=", shapes.size())
	quit()


func _fresh(shapes: Array, layout: Dictionary) -> Rules:
	var rules := Rules.new(1, Maps.Id.ROOFTOP)
	rules.terrain = shapes.duplicate()
	var xs: Array = layout.spawns
	for seat in 2:
		rules.feet[seat] = Vector2(xs[seat], rules._ground_below(xs[seat], 0.0))
	rules.facing[0] = 1.0
	rules.facing[1] = -1.0
	rules.phase = Rules.Phase.AIM
	return rules
