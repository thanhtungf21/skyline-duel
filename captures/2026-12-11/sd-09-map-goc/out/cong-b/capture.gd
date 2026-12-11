extends SceneTree

const Scene = preload("san_nhap.tscn")
const Setup = preload("setup.gd")
const Rules = Setup.Rules
const RainbowArt = preload("res://battle/rainbow_art.gd")
const STEP := 1.0 / 25.0

var stage: SubViewport
var field: Node2D
var out: String
var folder: String
var temple: bool
var frames: String
var hard_original: PackedByteArray
var draw_only := OS.get_environment("SD09_DRAW_ONLY") == "1"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	DisplayServer.window_set_size(Vector2i(320, 180))
	folder = out.path_join("../a/lop")
	temple = out.simplify_path().contains("/wind-temple/")
	frames = out.path_join("work")
	DirAccess.make_dir_recursive_absolute(frames)
	stage = SubViewport.new()
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	field = Scene.instantiate()
	stage.add_child(field)
	field.load_map(folder, temple)
	hard_original = field.art.hard.get_data()
	var shots: Array = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("lượt-bắn.json")))
	if not draw_only:
		await _opening()
		await _parallax()
	var flags := []
	for i in shots.size():
		var shot: Dictionary = shots[i]
		var gif := "p2" if i == 1 else ("p1" if i == 2 else "")
		var info := await _play(shot, str(i + 1), "" if draw_only else gif)
		flags.append(info)
	if draw_only:
		var file := out.path_join("render.json")
		var render: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
		render.frame = await _render_bench()
		_write_json(file, render)
		quit()
		return
	await _midgame()
	var main_finish := {"winner": field.rules.winner, "reason": field.rules.finish_reason,
		"fallen": Array(field.rules.fallen), "hp": Array(field.rules.health),
		"hard_pixels_unchanged": hard_original == field.art.hard.get_data()}
	var frame_bench := await _render_bench()
	var supplement := {}
	if temple:
		field.load_map(folder, temple)
		var bonus: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("lượt-phụ.json")))[0]
		supplement = await _play(bonus, "phu", "")
		await _save("07-lu-gach.png", out)
	_write_json(out.path_join("render.json"), {"shots": flags, "finish": main_finish,
		"supplement": supplement, "frame": frame_bench})
	quit()


func _opening() -> void:
	for width in [960, 640]:
		_size(width)
		for index in 2:
			field.mode = "Đầu trận · Camera P%d" % (index + 1)
			field.snap(index)
			await _save("01-%d-p%d.png" % [width, index + 1], frames)
	_size(960)
	field.art.soil.save_png(frames.path_join("mask-0.png"))
	_dump_terrain("0")


func _parallax() -> void:
	_size(960)
	field.mode = "Lia camera · P1 sang P2"
	var y: float = field.camera.y
	for i in 24:
		var t := smoothstep(0.0, 1.0, i / 23.0)
		field.camera = Vector2(lerpf(480.0, 960.0, t), y)
		await _save("lia-%03d.png" % i, frames)


func _play(shot: Dictionary, tag: String, gif: String) -> Dictionary:
	var rules = field.rules
	field.seat = rules.active
	assert(field.seat == int(shot.seat))
	Setup.prepare(rules, shot)
	for i in 2:
		assert(rules.feet[i].is_finite())
	field.rigs[field.seat].loadout.weapon = shot.get("weapon", Setup.WEAPONS[field.seat])
	field.shot_id = rules.weapons[field.seat].id
	field.snap(field.seat)
	field.angle = shot.angle
	field.power = shot.power
	field.trace.clear()
	field.blast_time = 10.0
	field.mode = "P%d · %s" % [field.seat + 1, shot.label]
	var frame := 0
	if not gif.is_empty():
		for i in 8:
			field.charging = true
			field.power = shot.power * (i + 1) / 8.0
			field.update_view(STEP * 2.0)
			await _save("%s-%03d.png" % [gif, frame], frames)
			frame += 1
	field.charging = false
	field.power = shot.power
	field.rigs[field.seat].play_fire(field.angle)
	rules.fire(shot.angle, shot.power / 100.0)
	var record := {"tag": tag, "falls": [], "patch_ms": 0.0}
	var step := 0
	var out_player := -1
	while rules.phase == Rules.Phase.FLIGHT:
		if not rules.advance_shot():
			continue
		var did_blast := false
		for event in rules.take_events():
			match event.type:
				"fall":
					field.rigs[event.player].start_fall(event.from, event.to)
					record.falls.append({"player": event.player + 1, "out": event.out,
						"from": [event.from.x, event.from.y], "to": [event.to.x, event.to.y]})
					if event.out:
						out_player = event.player
				"blast":
					did_blast = true
					var p: Vector2 = event.point
					for index in 2:
						if event.lost[index] > 0 and not rules.fallen[index]:
							var side := signf(rules.feet[index].x - p.x)
							field.rigs[index].play_hit(false, side, rules.facing[index], event.crit[index])
					record.impact = [p.x, p.y]
					record.radius = event.crater
					record.depth = event.crater_depth
					record.lost = Array(event.lost)
					record.cut = event.terrain_hit
					field.blast = event
					field.blast_time = 0.0
					if event.crater > 0.0:
						var before := Time.get_ticks_usec()
						var dirty: Rect2i = field.art.cut(event)
						record.patch_ms = (Time.get_ticks_usec() - before) / 1000.0
						record.dirty = [dirty.position.x, dirty.position.y, dirty.end.x, dirty.end.y]
						field.art.refresh_minimap(dirty)
					field.trace.clear()
		if not rules.flights.is_empty():
			field.trace.append(rules.flights[0].position)
			if field.trace.size() > 14:
				field.trace.remove_at(0)
		if out_player >= 0:
			var at: Vector2 = field.blast.point
			field.camera = field._clamp_camera(at + Vector2(0, 110))
			field.mode = "P%d mất mặt đỡ" % (out_player + 1)
			field.update_view(STEP * 2.0, at, false)
			if not draw_only:
				await _save("roi-truoc.png", frames)
		field.update_view(STEP, Vector2.INF if not did_blast else field.blast.point, out_player < 0)
		if not gif.is_empty() and (step % 2 == 0 or did_blast):
			await _save("%s-%03d.png" % [gif, frame], frames)
			frame += 1
		step += 1
	if not gif.is_empty() or out_player >= 0:
		for i in 14:
			field.update_view(STEP * 2.0, field.blast.point, out_player < 0)
			if not gif.is_empty():
				await _save("%s-%03d.png" % [gif, frame], frames)
				frame += 1
		if out_player >= 0:
			field.mode = "P%d rơi khỏi sân · P%d thắng" % [out_player + 1, rules.winner + 1]
			if not draw_only:
				await _save("roi-sau.png", frames)
	else:
		field.update_view(0.65, field.blast.point)
	if not draw_only:
		field.art.soil.save_png(frames.path_join("mask-%s.png" % tag))
		_dump_terrain(tag)
	return record


func _midgame() -> void:
	field.view = field.FIELD
	field.camera = field.FIELD / 2.0
	field.mode = "Sau sáu phát · P%d thắng" % (field.rules.winner + 1)
	for width in [960, 640]:
		_size(width)
		await _save("02-giua-tran-%d.png" % width, out)
	field.hud = false
	_size(1440)
	await _save("terrain-render.png", frames)
	field.hud = true
	field.view = field.VIEW
	_size(960)


func _size(width: int) -> void:
	stage.size = Vector2i(width, width * 9 / 16)
	field.scale = Vector2.ONE * (width / field.view.x)
	field.refresh()


func _save(name: String, dir: String) -> void:
	field.refresh()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := stage.get_texture().get_image()
	assert(image != null and image.save_png(dir.path_join(name)) == OK, name)


func _dump_terrain(tag: String) -> void:
	var shapes := {"fore": [], "dead": []}
	for r: Rect2 in field.rules.terrain:
		var layer := "dead" if r in field.rules.indestructible else "fore"
		shapes[layer].append([r.position.x, r.position.y, r.end.x, r.end.y])
	_write_json(frames.path_join("rects-%s.json" % tag), shapes)


func _render_bench() -> Dictionary:
	_size(1440)
	# 1440×810 framebuffer with the gameplay scroll and all depth layers active.
	field.camera = Vector2(720, 540)
	var report := {"preview_after_six_shots": await _measure_frames()}
	field.hide()
	var rainbow := RainbowArt.new()
	rainbow.match_state = Setup.Base.new(1, Rules.Maps.Id.RAINBOW)
	stage.add_child(rainbow)
	report.rainbow = await _measure_frames()
	rainbow.queue_free()
	field.show()
	_size(960)
	report.renderer = RenderingServer.get_video_adapter_name()
	report.method = "Xvfb 1440×810. Godot viewport instrumentation, CPU and GPU recorded independently. No PNG or readback in samples."
	return report


func _measure_frames() -> Dictionary:
	var rid := stage.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var cpu: Array[float] = []
	var gpu: Array[float] = []
	for i in 86:
		if field.visible:
			field.camera.x = 720.0 + 180.0 * sin(i * 0.09)
			field.refresh()
		await process_frame
		await RenderingServer.frame_post_draw
		if i >= 14:
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	RenderingServer.viewport_set_measure_render_time(rid, false)
	return {"samples": cpu.size(), "cpu_avg_ms": _average(cpu), "cpu_max_ms": cpu.max(),
		"gpu_avg_ms": _average(gpu), "gpu_max_ms": gpu.max()}


func _average(values: Array[float]) -> float:
	var sum := 0.0
	for v in values:
		sum += v
	return sum / values.size()


func _write_json(path: String, value: Variant) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(value, "  ", false) + "\n")
