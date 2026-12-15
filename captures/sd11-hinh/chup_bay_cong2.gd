extends SceneTree

## SD-11 Bay cổng 2: ném máy bay trong trận, bộ mặc định P1/P2, hai ghế, 960×540 và 640×360.
## Mỗi ghế: dải cận cảnh quanh lúc nhả (tụ, nhả 1/2/3/5/8 bước) và ảnh toàn màn lúc máy bay đang bay.
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ZOOM := 3

var out := ""


func _initialize() -> void:
	call_deferred("_run")


func _crop(arena, seat: int) -> Image:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var feet: Vector2 = arena.get_global_transform_with_canvas() * Vector2(arena.match_state.feet[seat])
	var facing: float = arena.match_state.facing[seat]
	var origin := Vector2i(feet) - Vector2i(70 if facing > 0 else 90, 85)
	var part := image.get_region(Rect2i(origin, Vector2i(160, 100)))
	part.resize(160 * ZOOM, 100 * ZOOM, Image.INTERPOLATE_NEAREST)
	return part


func _steps(arena, count: int) -> void:
	arena.set_physics_process(true)
	for k in count:
		await physics_frame
	arena.set_physics_process(false)
	await process_frame


func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	Rig.reduced_motion = false
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		for seat in 2:
			var arena = Arena.instantiate()
			arena.map_id = 1
			var list: Array[Dictionary] = [Catalog.starter(), Catalog.starter(1)]
			arena.fighter_loadouts = list
			root.add_child(arena)
			await process_frame
			var s: Rules = arena.match_state
			s.wind = 0.0
			for i in 2:
				var x := 400.0 if i == 0 else 560.0
				s.feet[i] = Vector2(x, s._ground_below(x, -INF))
			s.facing[0] = 1.0
			s.facing[1] = -1.0
			s.active = seat
			arena._look_at_point((s.feet[0] + s.feet[1]) * 0.5)
			for f in 10:
				await process_frame
			arena._use_item(Rules.Item.TELEPORT)
			arena.angle = 50.0
			arena._start_charge(arena.ChargeSource.BUTTON)
			await _steps(arena, 30)
			arena.power = 0.45
			var frames: Array[Image] = [await _crop(arena, seat)]
			arena._release_charge(arena.ChargeSource.BUTTON)
			var done := 0
			for at in [1, 2, 3, 5, 8]:
				await _steps(arena, at - done)
				done = at
				frames.append(await _crop(arena, seat))
			if size.x == 960:
				var row := Image.create(160 * ZOOM * frames.size(), 100 * ZOOM, false, frames[0].get_format())
				for i in frames.size():
					row.blit_rect(frames[i], Rect2i(Vector2i.ZERO, frames[i].get_size()), Vector2i(i * 160 * ZOOM, 0))
				row.resize(row.get_width() / 2, row.get_height() / 2, Image.INTERPOLATE_LANCZOS)
				row.save_png("%s/nha-p%d.png" % [out, seat + 1])
			for at in [20, 45]:
				await _steps(arena, at - done)
				done = at
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/bay-%dx%d-p%d-%02d.png" % [out, size.x, size.y, seat + 1, at])
			print("Saved ", size, " p", seat + 1)
			arena.queue_free()
			await process_frame
	quit()
