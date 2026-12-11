extends SceneTree
## Chạy qua tools/capture-script.sh. Đầu ra là từng ảnh SubViewport của Godot.
const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Skyport = preload("res://battle/skyport_art.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Preview = preload("lu-gach.gd")
const VIEW := Vector2(960, 540)
const SHOOTER := Vector2(132, 549)
const TARGET := Vector2(352, 549)
const AIM := 37.0
const POWER := .17
const VARIANTS := {
	"thuong": -1, "pow": -1, "st": Rules.Item.DAMAGE_30, "plus-1": Rules.Item.PLUS_ONE,
	"plus-2": Rules.Item.PLUS_TWO, "x3": Rules.Item.TRIPLE, "giam-thuong": -1, "giam-pow": -1,
}

var out: String
var viewport: SubViewport
var space: Node2D
var map: Node2D
var preview: Preview
var state: Rules
var metadata := {}
var measurements := {}
var all_volleys := {}
var current_tag := ""
var origin := Vector2.ZERO


func _initialize() -> void:
	call_deferred("_run")


func _texture(path: String, mipmaps: bool) -> ImageTexture:
	var image := Image.load_from_file(path)
	assert(not image.is_empty(), path)
	if mipmaps:
		image.fix_alpha_edges()
		image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _load() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(VIEW)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	space = Node2D.new()
	viewport.add_child(space)
	map = Skyport.new()
	space.add_child(map)
	preview = Preview.new()
	space.add_child(preview)
	preview.m = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("sprites/moc.json")))
	for dir in ["sprites", "preview/lop"]:
		var folder := out.path_join(dir)
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() == "png":
				preview.art[file.get_basename()] = _texture(folder.path_join(file), file != "vung-dau.png")
	preview.setup()
	assert(not preview.look_pilot.is_empty() and not preview.look_target.is_empty())
	assert(preview.vec(preview.m.p2.nha) == Rules.MUZZLE_OFFSET)


func _write_json(file: String, value: Dictionary) -> void:
	var output := FileAccess.open(out.path_join(file), FileAccess.WRITE)
	output.store_string(JSON.stringify(value, "\t") + "\n")
	output.close()


func _render(file: String, size: Vector2i, zoom: float) -> void:
	viewport.size = size
	space.position = -origin * zoom
	space.scale = Vector2.ONE * zoom
	preview.queue_redraw()
	map.queue_redraw()
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	assert(image.get_size() == size)
	assert(image.save_png(out.path_join(file)) == OK, file)


func _mirror(point: Vector2, seat: int) -> Vector2:
	return point if seat == 0 else Vector2(Maps.WIDTH - point.x, point.y)


func _reset(seat: int, variant: String) -> void:
	var item := Catalog.item("weapon_brick")
	var stats: Dictionary = item.combat.duplicate()
	stats.launch = item.hold.launch
	var loadouts: Array[Dictionary] = [stats.duplicate(), stats.duplicate()]
	state = Rules.new(11, Maps.Id.SKYPORT, false, true, 0, 0, loadouts)
	state.active = seat
	state.wind = 0.0
	state.feet[seat] = _mirror(SHOOTER, seat)
	state.feet[1 - seat] = _mirror(TARGET, seat)
	map.match_state = state
	preview.state = state
	preview.shooter = seat
	preview.pose = "nghi"
	preview.frame_time = 0.0
	preview.progress = 0.0
	preview.aim = AIM
	preview.is_pow = variant.ends_with("pow")
	preview.boost = variant == "st"
	preview.reduced = variant.begins_with("giam")
	preview.snapshots.clear()
	preview.rounds.clear()
	preview.recent_blast.clear()
	if preview.is_pow:
		state.rage[seat] = Rules.MAX_RAGE
		assert(state.toggle_rage())
	if VARIANTS[variant] >= 0:
		assert(state.toggle_item(VARIANTS[variant]))


func _view(seat: int, focus: Variant) -> Vector2:
	var baseline := Vector2(0 if seat == 0 else Maps.WIDTH - VIEW.x, 190)
	if focus is Vector2 and not Rect2(baseline + Vector2(76, 75), VIEW - Vector2(152, 151)).has_point(focus):
		return (focus - VIEW * .5).clamp(Vector2.ZERO, Vector2(Maps.WIDTH, Maps.HEIGHT) - VIEW)
	return baseline


func _pair(seat: int, name: String, focus: Variant = null, gauge := false) -> void:
	origin = _view(seat, focus)
	var tag := ("%s-%s-" % ["phai" if seat == 0 else "trai", name])
	var frames := {}
	for width in [960, 640]:
		var size := Vector2i(width, width * 9 / 16)
		var z := float(width) / VIEW.x
		var file := "godot/" + tag + str(width) + ".png"
		await _render(file, size, z)
		frames[str(width)] = file
	var facing: float = state.facing[seat]
	var entry := {"khung": frames, "goc_nhin": [origin.x, origin.y],
		"chan": [state.feet[seat].x, state.feet[seat].y], "huong": facing, "goc": preview.aim,
		"thuoc": gauge, "giay": preview.frame_time, "variant": current_tag}
	if focus is Vector2:
		entry.tam = [focus.x, focus.y]
	if not preview.recent_blast.is_empty():
		var event: Dictionary = preview.recent_blast
		entry.va_cham = {"tam": [event.point.x, event.point.y], "ho": event.crater,
			"sat_thuong": event.radius, "tuoi": preview.blast_age}
	entry.dan = preview.snapshots.map(func(shot: Dictionary) -> Dictionary:
		return {"tam": [shot.position.x, shot.position.y], "round": shot.round, "lane": shot.lane})
	metadata[tag.trim_suffix("-")] = entry


func _poses(seat: int) -> void:
	current_tag = "thuong"
	_reset(seat, "thuong")
	for pose in ["nghi", "bo-a", "bo-b", "rut", "giu"]:
		preview.pose = pose
		if pose == "bo-b":
			state.feet[seat].x += 12.0 * state.facing[seat]
		if pose == "rut":
			state.feet[seat] = _mirror(SHOOTER, seat)
			preview.frame_time = .10
		if pose == "giu":
			preview.frame_time = preview.m.nhip.rut
			preview.aim = 25
		await _pair(seat, "thuong-" + pose, null, pose == "giu")
	current_tag = "pow"
	_reset(seat, "pow")
	for pose in ["go", "rung", "giu"]:
		preview.pose = pose
		match pose:
			"go":
				preview.frame_time = .09
				preview.progress = .75
			"rung":
				preview.frame_time = .29
				preview.progress = (.29 - float(preview.m.nhip.go)) / float(preview.m.nhip.rung)
			"giu":
				preview.frame_time = float(preview.m.nhip.go) + float(preview.m.nhip.rung)
				preview.progress = 1
				preview.aim = 65
		await _pair(seat, "pow-" + pose, null, pose == "giu")


func _shot(seat: int, variant: String) -> void:
	current_tag = variant
	_reset(seat, variant)
	var main := variant in ["thuong", "pow"]
	var many := variant in ["plus-1", "plus-2"]
	var launch_times: Array[float] = []
	var impacts := []
	var first_blast := {}
	var captured_rounds: Array[int] = []
	var fall_events := []
	var max_live := 0
	preview.pose = "nha"
	state.fire(AIM, POWER)
	assert(not state.flights.is_empty() and state.flights[0].position == state.muzzle(AIM))
	preview.snapshots.assign(state.flights)
	if main:
		await _pair(seat, variant + "-nha", state.muzzle(AIM), true)
	for tick in range(1, 310):
		preview.frame_time = float(tick) * Rules.STEP
		state.advance_shot()
		for event in state.take_events():
			match event.type:
				"launch":
					preview.rounds[event.round] = preview.frame_time if event.round > 0 else 0.0
					launch_times.append(preview.rounds[event.round])
				"blast":
					impacts.append({"ho": event.crater, "sat_thuong": event.radius,
						"khoet": event.terrain_hit, "tam": [event.point.x, event.point.y]})
					if first_blast.is_empty():
						first_blast = event
				"fall":
					fall_events.append({"rach_san": event.out, "do_sau": event.to.y - event.from.y})
		preview.snapshots.assign(state.flights)
		max_live = maxi(max_live, preview.snapshots.size())
		var flight_sample := 32 if variant == "x3" else 9
		if tick == flight_sample and not many and not preview.snapshots.is_empty():
			preview.pose = "bay"
			if variant == "x3":
				assert(preview.snapshots.size() == 3, "Ảnh ×3 phải còn ba viên trên trời")
			await _pair(seat, variant + "-bay", preview.snapshots[0].position)
		if many:
			for flight in preview.snapshots:
				var round_id: int = flight.round
				if not round_id in captured_rounds and preview.frame_time - float(preview.rounds.get(round_id, 0.0)) >= .12:
					captured_rounds.append(round_id)
					preview.pose = "bay"
					await _pair(seat, "%s-nha-%d" % [variant, round_id + 1], flight.position)
		if state.phase != Rules.Phase.FLIGHT:
			break
	assert(not main or impacts.size() == 1)
	assert(variant != "x3" or max_live == 3)
	assert(not many or launch_times.size() == (2 if variant == "plus-1" else 3))
	assert(not many or captured_rounds.size() == launch_times.size())
	if main:
		preview.pose = "deo-lai"
		preview.recent_blast = first_blast
		var effects: Array = preview.m.nhip["no_" + variant]
		for index in range(effects.size()):
			preview.blast_age = effects[index] + .001
			var name: String = ["chop", "manh", "bui", "tan", "ho"][index]
			await _pair(seat, variant + "-" + name, first_blast.point)
	all_volleys[("%d-%s" % [seat, variant])] = {"phat": launch_times, "dan_dong_thoi": max_live,
		"va_cham": impacts, "roi": fall_events}


func _staged_crater(seat: int, variant: String) -> void:
	# Dùng cùng ca mục tiêu gần mép hố của A2 để so chiều sâu rơi, độc lập vị trí đạn bay ở ảnh chuỗi.
	current_tag = variant + "-ca-do"
	_reset(seat, variant)
	state._volley_shooter = seat
	state.feet[1 - seat] = _mirror(Vector2(211, 549), seat)
	var point := _mirror(Vector2(196, 549), seat)
	state._apply_blast(point, 1.0, Rules.Ammo.NORMAL)
	var result := {}
	for event in state.take_events():
		if event.type == "blast":
			preview.recent_blast = event
			result.merge({"ho": event.crater, "sat_thuong": event.radius, "khoet": event.terrain_hit})
		if event.type == "fall":
			result.merge({"roi": event.to.y - event.from.y, "roi_khoi_san": event.out})
	assert(result.ho == 32.0 and result.sat_thuong == 82.0 and result.roi > 0.0)
	preview.pose = "deo-lai"
	preview.blast_age = .7
	await _pair(seat, variant + "-ho-ban-kinh", point)
	measurements["%d-%s" % [seat, variant]] = result


func _masks() -> void:
	map.hide()
	var size := Vector2i(320, 244)
	for seat in [0, 1]:
		for sample in [["960", 1.0], ["640", 2.0/3.0], ["x4", 4.0]]:
			var zoom: float = sample[1]
			_reset(seat, "thuong")
			origin = state.feet[seat] - Vector2(160.0, 193.0) / zoom
			preview.marker_mode = "dau"
			await _render("preview/mat-na/%s-%d-dau.png" % [sample[0], seat], size, zoom)
			preview.marker_mode = "vat"
			for pose in ["deo", "gach", "pow"]:
				preview.pose = "nghi" if pose == "deo" else "giu"
				preview.is_pow = pose == "pow"
				await _render("preview/mat-na/%s-%d-%s.png" % [sample[0], seat, pose], size, zoom)
	origin = Vector2.ZERO
	preview.marker_mode = "luoi"
	await _render("preview/mat-na/dan-640.png", Vector2i(960, 864), 1.0)
	preview.marker_mode = ""
	map.show()


func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out.path_join("godot"))
	DirAccess.make_dir_recursive_absolute(out.path_join("preview/mat-na"))
	_load()
	for seat in [0, 1]:
		await _poses(seat)
		for variant: String in VARIANTS:
			await _shot(seat, variant)
		for variant: String in ["thuong", "pow"]:
			await _staged_crater(seat, variant)
	await _masks()
	_write_json("preview/khung.json", metadata)
	_write_json("preview/luat.json", {"loat": all_volleys, "ca_do": measurements})
	print("Lu Gạch B: ", metadata.size() * 2, " khung, ", all_volleys.size(), " lượt bắn")
	quit()
