extends SceneTree

## Rà bộ đồ và tóc trong trận: mỗi bộ phối ở hai ghế (nhìn phải, nhìn trái), lúc chờ và lúc tụ.
## Một hàng mỗi bộ: [P1 chờ, P1 tụ, P2 chờ, P2 tụ].
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ZOOM := 5

var out := ""


func _looks() -> Dictionary:
	var looks := {}
	looks["01-p1-mac-dinh"] = Catalog.starter()
	looks["02-p2-mac-dinh"] = Catalog.starter(1)
	var a := Catalog.clothing_parts("shirt_pilot")
	a.hair = "hair_short"
	looks["03-ao-phi-cong-toc-ngan"] = a
	looks["04-set-phi-cong"] = {"outfit": "outfit_male_pilot", "hair": "hair_short"}
	looks["05-set-nhan-gia-gio"] = {"outfit": "outfit_male_wind_ninja", "hair": "hair_short"}
	var u := Catalog.clothing_parts("shirt_utility")
	u.hair = "hair_tousled"
	looks["06-ao-da-ngoai-toc-roi"] = u
	var c := Catalog.clothing_parts("shirt_commander")
	c.hair = "hair_swept"
	looks["07-ao-chi-huy-toc-vuot"] = c
	var f := Catalog.clothing_parts("shirt_pilot")
	f.frame = "female"
	f.hair = "hair_bob"
	looks["08-nu-ao-phi-cong-toc-bob"] = f
	var fp := {"outfit": "outfit_female_pilot", "frame": "female", "hair": "hair_bob"}
	looks["09-nu-set-phi-cong"] = fp
	var h := Catalog.clothing_parts("shirt_pilot")
	h.hair = "hair_short"
	h.hat = "hat_aviator"
	looks["10-ao-phi-cong-mu-phi-cong"] = h
	return looks


func _initialize() -> void:
	call_deferred("_run")


func _crop(arena, seat: int) -> Image:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var feet: Vector2 = arena.get_global_transform_with_canvas() * Vector2(arena.match_state.feet[seat])
	var part := image.get_region(Rect2i(Vector2i(feet) - Vector2i(40, 62), Vector2i(80, 70)))
	part.resize(80 * ZOOM, 70 * ZOOM, Image.INTERPOLATE_NEAREST)
	return part


func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	Rig.reduced_motion = true
	var looks := _looks()
	for key: String in looks:
		var frames: Array[Image] = []
		for seat in 2:
			var arena = Arena.instantiate()
			arena.map_id = 1
			var look: Dictionary = looks[key].duplicate()
			look.weapon = "weapon_lightning"
			var list: Array[Dictionary] = [look, look.duplicate()]
			arena.fighter_loadouts = list
			root.add_child(arena)
			await process_frame
			var s: Rules = arena.match_state
			for i in 2:
				var x := 420.0 if i == 0 else 540.0
				s.feet[i] = Vector2(x, s._ground_below(x, -INF))
			s.facing[0] = 1.0
			s.facing[1] = -1.0
			s.active = seat
			arena._look_at_point((s.feet[0] + s.feet[1]) * 0.5)
			for f in 12:
				await process_frame
			frames.append(await _crop(arena, seat))
			arena.angle = 45.0
			arena._start_charge(arena.ChargeSource.BUTTON)
			for f in 40:
				await process_frame
			arena.power = 0.4
			frames.append(await _crop(arena, seat))
			arena.queue_free()
			await process_frame
		var row := Image.create(80 * ZOOM * 4, 70 * ZOOM, false, frames[0].get_format())
		for i in 4:
			row.blit_rect(frames[i], Rect2i(Vector2i.ZERO, frames[i].get_size()), Vector2i(i * 80 * ZOOM, 0))
		row.save_png("%s/%s.png" % [out, key])
		print("Saved ", key)
	quit()
