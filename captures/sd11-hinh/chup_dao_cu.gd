extends SceneTree

## Tay và vũ khí khi dùng đạo cụ (Bay, Băng, Hạt nhân, x3) với Sấm Sét, hai ghế, từng pha:
## vừa chọn, đang tụ, ngay sau nhả và khi đạn đang bay. Ghép mỗi đạo cụ thành một hàng.
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ZOOM := 4
const ITEMS := {"bay": Rules.Item.TELEPORT, "bang": Rules.Item.FREEZE, "hat-nhan": Rules.Item.NUCLEAR,
	"x3": Rules.Item.TRIPLE}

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
			a.weapon = "weapon_lightning"
			var b := Catalog.starter(1)
			b.weapon = "weapon_lightning"
			b.frame = "female"
			b.hair = "hair_bob"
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
			arena._use_item(ITEMS[key])
			var frames: Array[Image] = []
			for f in 4:
				await process_frame
			frames.append(await _crop(arena, seat))
			arena.angle = 50.0
			arena._start_charge(arena.ChargeSource.BUTTON)
			for f in 40:
				await process_frame
			arena.power = 0.5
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
