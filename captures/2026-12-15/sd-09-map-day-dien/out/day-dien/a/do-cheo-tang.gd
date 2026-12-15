extends SceneTree

## Dây Điện cổng A: đo bắn chéo tầng bằng MatchRules thật.
## godot --headless --path . --script res://captures/2026-12-15/sd-09-map-day-dien/out/day-dien/a/do-cheo-tang.gd -- <thư-mục-hướng>
## Người bắn P1 đứng nửa trái, mục tiêu P2 đứng nửa phải. Mỗi cặp (tầng bắn, tầng đích, x đứng) quét góc 15..85 bước 5,
## lực 0..100%, gió 0 và ±4. Ghi do-cheo-tang.json: số phát trúng, dải góc trúng, mốc lực tốt nhất ở 45° và 60°.

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const WINDS := [0.0, 4.0, -4.0]
const STANDS := [200.0, 400.0]  # x người bắn; đích đứng ở gương của x này (1440 - x) và cả x đích 1240 cố định
const TIERS := 3


func _initialize() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("terrain.json")))
	var shapes: Array = []
	var hard: Array = []
	for layer in ["fore", "dead"]:
		for r in data[layer]:
			var rect := Rect2(r[0], r[1], r[2], r[3])
			shapes.append(rect)
			if layer == "dead":
				hard.append(rect)
	var tops := {}
	for x in STANDS:
		tops[x] = _tier_tops(shapes, x)
		tops[1440.0 - x] = _tier_tops(shapes, 1440.0 - x)
	var out := []
	for sx: float in STANDS:
		for tier_a in TIERS:
			for tier_b in TIERS:
				var ex := 1440.0 - sx
				var ya: float = tops[sx][tier_a]
				var yb: float = tops[ex][tier_b]
				var row := {"shooter_x": sx, "target_x": ex, "tier_shooter": tier_a + 1, "tier_target": tier_b + 1, "winds": {}}
				for wind in WINDS:
					var rules := _fresh(shapes, hard)
					rules.feet[0] = Vector2(sx, ya)
					rules.feet[1] = Vector2(ex, yb)
					rules.active = 0
					rules.wind = wind
					var buckets: Array[Array] = rules._aim_terrain_buckets()
					var inverses: Array[Transform2D] = rules._fighter_inverses()
					var accel := Vector2(rules.wind * Rules.WIND_ACCELERATION, Rules.GRAVITY)
					var hits_total := 0
					var angles_hit := []
					var best := {}
					var self_hits := 0
					for angle in range(15, 86, 5):
						var n := 0
						var best_f := 0.0
						var best_p := -1
						for percent in 101:
							var trace: Array[Vector2] = [rules.muzzle()]
							var launch: Vector2 = Rules._launch_velocity(float(angle), Rules.launch_speed(percent / 100.0), rules.facing[0])
							var impact: Vector2 = rules._aim_impact(rules.muzzle(), launch, accel, buckets, inverses, trace)
							if not impact.is_finite():
								continue
							var f: float = rules._falloff(impact, 1)
							if f > 0.0:
								n += 1
								if f > best_f:
									best_f = f
									best_p = percent
							elif rules._falloff(impact, 0) > 0.0:
								self_hits += 1
						if n > 0:
							hits_total += n
							angles_hit.append(angle)
							best[str(angle)] = best_p
					row.winds[str(wind)] = {"hits": hits_total, "angles": angles_hit, "best": best, "self": self_hits}
				out.append(row)
	var file := FileAccess.open(dir.path_join("do-cheo-tang.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(out))
	print("ok ", out.size(), " cap")
	quit()


## Mặt trên của từng tầng dây tại x (sắp theo y tăng): lấy đỉnh các Rect2 phủ cột x, gộp các cột liền nhau thành một mặt.
func _tier_tops(shapes: Array, x: float) -> Array:
	var ys := []
	for r: Rect2 in shapes:
		if x >= r.position.x and x < r.end.x:
			ys.append(r.position.y)
	ys.sort()
	var tops := []
	for y: float in ys:
		if tops.is_empty() or y - tops[-1] > 60.0:
			tops.append(y)
	return tops


func _fresh(shapes: Array, hard: Array) -> Rules:
	var rules := Rules.new(1, Maps.Id.WIND_TEMPLE)
	rules.terrain = shapes.duplicate()
	rules._indestructible.clear()
	for r: Rect2 in hard:
		rules._indestructible[r] = true
	rules.facing[0] = 1.0
	rules.facing[1] = -1.0
	rules.phase = Rules.Phase.AIM
	return rules
