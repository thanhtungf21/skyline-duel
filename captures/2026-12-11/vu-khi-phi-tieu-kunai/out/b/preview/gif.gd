extends SceneTree
## GIF chuyển động Phi Tiêu cổng B, theo cách sd11_luu_dan_gif.gd: chụp liên tục từng khung.
## Mô phỏng một lượt bắn bằng MatchRules thật (bản đồ Bến Mây), ghi trạng thái từng tick 60 Hz,
## rồi phát lại ở 50 khung/giây. Đạn ở vị trí luật (bước 25 Hz) như arena.gd; góc xoay tính theo
## thời gian hiển thị như phi-tieu.gd.
## Chạy: tools/capture-script.sh res://captures/2026-12-11/vu-khi-phi-tieu-kunai/out/b/preview/gif.gd <out/b>
## Ra: <out/b>/gif/khung/<clip>-NNN.png và gif/clip.json; ghép GIF bằng preview/ghep-gif.py.
const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Skyport = preload("res://battle/skyport_art.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Preview = preload("phi-tieu.gd")
const SHOOTER := Vector2(132, 549)
const TARGET := Vector2(352, 549)
const AIM := 37.0
const POWER := .17
const FPS := 50.0
const CLOSE := Vector2i(480, 320)
const CLOSE_ZOOM := 4.0

var out: String
var viewport: SubViewport
var space: Node2D
var map: Node2D
var preview: Preview
var clips := {}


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


func _state(is_pow: bool) -> Rules:
	var item := Catalog.item("weapon_dart")
	var stats: Dictionary = item.combat.duplicate()
	stats.launch = item.hold.launch
	var loadouts: Array[Dictionary] = [stats.duplicate(), stats.duplicate()]
	var state := Rules.new(11, Maps.Id.SKYPORT, false, true, 0, 0, loadouts)
	state.active = 0
	state.wind = 0.0
	state.feet[0] = SHOOTER
	state.feet[1] = TARGET
	if is_pow:
		state.rage[0] = Rules.MAX_RAGE
		assert(state.toggle_rage())
	return state


## Một lượt bắn: danh sách đạn mỗi tick 60 Hz và sự kiện chạm. Trạng thái `after` có hố đã khoét.
func _simulate(is_pow: bool) -> Dictionary:
	var state := _state(is_pow)
	state.fire(AIM, POWER)
	var ticks: Array = [state.flights.duplicate(true)]
	var blast := {}
	var blast_tick := -1
	for tick in range(1, 400):
		state.advance_shot()
		for event in state.take_events():
			if event.type == "blast" and blast.is_empty():
				blast = event
				blast_tick = tick
		ticks.append(state.flights.duplicate(true))
		if not blast.is_empty():
			break
	assert(not blast.is_empty(), "Đạn phải chạm đất")
	assert(blast.crater == 18.0 and blast.radius == 82.0)
	return {"ticks": ticks, "blast": blast, "blast_time": blast_tick * Rules.STEP, "after": state}


## Kịch bản theo thời gian: t < 0 là pha tay (rút/gỡ, giữ lực), t = 0 nhả, sau đó bay và chạm.
func _windup(is_pow: bool) -> Array:
	var n: Dictionary = preview.m.nhip
	if is_pow:
		return [["nghi", .30], ["go", float(n.go)], ["rung", float(n.xoay_tay)], ["giu", .50]]
	return [["nghi", .30], ["rut", float(n.rut)], ["giu", .60]]


func _windup_length(steps: Array) -> float:
	var total := 0.0
	for step in steps:
		total += float(step[1])
	return total


func _blast_length(is_pow: bool) -> float:
	return float(preview.m.nhip["no_" + ("pow" if is_pow else "thuong")].back())


## Đặt preview về đúng thời điểm t của lượt bắn; trả về vị trí đạn (hoặc điểm chạm) để camera bám.
func _pose_at(shot: Dictionary, steps: Array, t: float, before: Rules) -> Vector2:
	preview.snapshots.clear()
	preview.recent_blast = {}
	preview.rounds = {0: 0.0}
	if t < 0.0:
		var clock := -_windup_length(steps)
		for step in steps:
			var length: float = step[1]
			if t < clock + length or step == steps.back():
				preview.pose = step[0]
				preview.progress = clampf((t - clock) / length, 0.0, 1.0)
				break
			clock += length
		preview.frame_time = 0.0
		map.match_state = before
		preview.state = before
		return SHOOTER + Rules.MUZZLE_OFFSET
	preview.frame_time = t
	var blast_time: float = shot.blast_time
	if t >= blast_time:
		preview.pose = "deo-lai"
		preview.recent_blast = shot.blast
		preview.blast_age = t - blast_time
		map.match_state = shot.after
		preview.state = shot.after
		return shot.blast.point
	map.match_state = before
	preview.state = before
	preview.pose = "nha" if t < float(preview.m.nhip.chop_phong) else "bay"
	var ticks: Array = shot.ticks
	var index := mini(int(floor(t / Rules.STEP)), ticks.size() - 1)
	preview.snapshots.assign(ticks[index])
	return preview.snapshots[0].position if not preview.snapshots.is_empty() else shot.blast.point


func _render(file: String, size: Vector2i, zoom: float, origin: Vector2) -> void:
	viewport.size = size
	space.position = -origin * zoom
	space.scale = Vector2.ONE * zoom
	preview.queue_redraw()
	map.queue_redraw()
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	assert(image.save_png(out.path_join("gif/khung/" + file)) == OK, file)


func _clamp_view(origin: Vector2, size: Vector2i, zoom: float) -> Vector2:
	return origin.clamp(Vector2.ZERO, Vector2(Maps.WIDTH, Maps.HEIGHT) - Vector2(size) / zoom)


## clip: tên, khoảng thời gian, cỡ ảnh, zoom, cách đặt camera, tốc độ phát.
func _clip(name: String, shot: Dictionary, steps: Array, from: float, to: float,
		size: Vector2i, zoom: float, camera: Callable, speed: float, title: String) -> void:
	var before := _state(preview.is_pow)
	var frame := 0
	var t := from
	while t <= to + .0001:
		var focus := _pose_at(shot, steps, t, before)
		var origin: Vector2 = _clamp_view(camera.call(focus) - Vector2(size) / zoom * .5, size, zoom)
		await _render("%s-%03d.png" % [name, frame], size, zoom, origin)
		frame += 1
		t += 1.0 / FPS
	clips[name] = {"khung": frame, "ms": roundi(1000.0 / FPS / speed), "toc_do": speed, "tieu_de": title,
		"giay": [from, to]}
	print(name, ": ", frame, " khung")


func _variant(is_pow: bool) -> void:
	var tag := "pow" if is_pow else "thuong"
	var label := "Pow · shuriken" if is_pow else "Thường · kunai"
	preview.is_pow = is_pow
	preview.boost = false
	preview.reduced = false
	preview.shooter = 0
	preview.aim = AIM
	var shot := _simulate(is_pow)
	var steps := _windup(is_pow)
	var start := -_windup_length(steps)
	var blast_time: float = shot.blast_time
	var end: float = blast_time + _blast_length(is_pow)
	var impact: Vector2 = shot.blast.point
	# Toàn cảnh ×2, camera cố định ôm người bắn, đường bay, mục tiêu.
	var bounds := Rect2(SHOOTER + Vector2(-30, -60), Vector2.ZERO).expand(TARGET + Vector2(30, 10)).expand(impact)
	for positions: Array in shot.ticks:
		for flight: Dictionary in positions:
			bounds = bounds.expand(flight.position)
	var wide := Vector2i(960, 540)
	var wide_zoom := minf(2.0, minf(wide.x / (bounds.size.x + 40.0), wide.y / (bounds.size.y + 40.0)))
	var middle := bounds.get_center()
	await _clip(tag + "-toan", shot, steps, start, end + .60, wide, wide_zoom,
		func(_focus: Vector2) -> Vector2: return middle, 1.0, "%s · toàn lượt ×%.1f" % [label, wide_zoom])
	# Nhân vật ×4: pha tay đến khi thu về.
	var body := SHOOTER + Vector2(6, -20)
	await _clip(tag + "-nhan-vat", shot, steps, start, .40, CLOSE, CLOSE_ZOOM,
		func(_focus: Vector2) -> Vector2: return body, .5, "%s · nhân vật ×4 · chậm ×0,5" % label)
	# Đạn bay ×4: camera bám đạn từ lúc nhả tới ngay trước khi chạm.
	await _clip(tag + "-dan-bay", shot, steps, 0.0, blast_time - .001, CLOSE, CLOSE_ZOOM,
		func(focus: Vector2) -> Vector2: return focus, .5, "%s · đạn bay ×4 · chậm ×0,5" % label)
	# Va chạm ×4: 0,16 s trước khi chạm tới hết hiệu ứng, cộng nghỉ ngắn.
	var hit := impact + Vector2(0, -14)
	await _clip(tag + "-va-cham", shot, steps, blast_time - .16, end + .30, CLOSE, CLOSE_ZOOM,
		func(_focus: Vector2) -> Vector2: return hit, .5, "%s · va chạm ×4 · chậm ×0,5" % label)


func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out.path_join("gif/khung"))
	_load()
	for is_pow: bool in [false, true]:
		await _variant(is_pow)
	var file := FileAccess.open(out.path_join("gif/clip.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(clips, "\t") + "\n")
	file.close()
	print("Phi Tiêu GIF: ", clips.size(), " clip")
	quit()
