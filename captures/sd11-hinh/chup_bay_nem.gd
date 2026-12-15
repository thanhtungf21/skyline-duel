extends SceneTree

## Bay theo tư thế ném cầm máy bay (SD-11 cổng 1): bộ mặc định P1/P2, hai ghế; so với Lu Gạch ném thường.
## Khung: vừa chọn, tụ 6/20/40 khung, sau nhả 3/8/14 bước.
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ZOOM := 4
const ITEMS := {"bay": Rules.Item.TELEPORT, "gach": -1}

var out := ""


func _initialize() -> void:
	call_deferred("_run")


func _crop(arena, seat: int) -> Image:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var feet: Vector2 = arena.get_global_transform_with_canvas() * Vector2(arena.match_state.feet[seat])
	var part := image.get_region(Rect2i(Vector2i(feet) - Vector2i(50, 75), Vector2i(100, 90)))
	part.resize(100 * ZOOM, 90 * ZOOM, Image.INTERPOLATE_NEAREST)
	return part


func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	Rig.reduced_motion = false
	for key: String in ITEMS:
		for seat in 2:
			var arena = Arena.instantiate()
			arena.map_id = 1
			var a := Catalog.starter()
			var b := Catalog.starter(1)
			if key == "gach":
				a.weapon = "weapon_brick"
				b.weapon = "weapon_brick"
			var list: Array[Dictionary] = [a, b]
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
			if ITEMS[key] >= 0:
				arena._use_item(ITEMS[key])
			var frames: Array[Image] = []
			for f in 4:
				await process_frame
			frames.append(await _crop(arena, seat))
			arena.angle = 50.0
			arena._start_charge(arena.ChargeSource.BUTTON)
			var waited := 0
			for at in [6, 20, 40]:
				arena.set_physics_process(true)
				for k in at - waited:
					await physics_frame
				arena.set_physics_process(false)
				waited = at
				arena.power = 0.5
				await process_frame
				frames.append(await _crop(arena, seat))
			arena._release_charge(arena.ChargeSource.BUTTON)
			for step in [3, 8, 14]:
				arena.set_physics_process(true)
				for k in step:
					await physics_frame
				arena.set_physics_process(false)
				await process_frame
				frames.append(await _crop(arena, seat))
			var row := Image.create(100 * ZOOM * frames.size(), 90 * ZOOM, false, frames[0].get_format())
			for i in frames.size():
				row.blit_rect(frames[i], Rect2i(Vector2i.ZERO, frames[i].get_size()), Vector2i(i * 100 * ZOOM, 0))
			row.resize(row.get_width() / 2, row.get_height() / 2, Image.INTERPOLATE_LANCZOS)
			row.save_png("%s/%s-p%d.png" % [out, key, seat + 1])
			print("Saved ", key, seat + 1)
			arena.queue_free()
			await process_frame
	quit()
