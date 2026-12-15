extends SceneTree

## Phản hồi chơi thử 2026-12-14 · nhóm SD-11 hình: current look of Sấm Sét slung on the back, normal
## and Pow charge, the Fly (Bay) throw and hair, both facings, male (P1) and female (P2).
## Run: tools/capture-script.sh res://captures/sd11-hinh/chup_hien_trang.gd <dir>
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ZOOM := 4

var out := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _loadouts(female_hair: String) -> Array[Dictionary]:
	var a := Catalog.starter()
	a.weapon = "weapon_lightning"
	var b := Catalog.starter(1)
	b.weapon = "weapon_lightning"
	b.frame = "female"
	b.hair = female_hair
	var list: Array[Dictionary] = [a, b]
	return list


func _open(female_hair := "hair_bob") -> void:
	arena = Arena.instantiate()
	arena.map_id = 1
	arena.fair_mode = false
	arena.fighter_loadouts = _loadouts(female_hair)
	root.add_child(arena)
	await process_frame
	var s: Rules = arena.match_state
	s.wind = 0.0
	s.active = 0
	for i in 2:
		var x := 420.0 if i == 0 else 540.0
		s.feet[i] = Vector2(x, s._ground_below(x, -INF))
	s.facing[0] = 1.0
	s.facing[1] = -1.0
	arena._look_at_point((s.feet[0] + s.feet[1]) * 0.5)
	for f in 20:
		await process_frame


func _shot(name: String, seats := [0, 1]) -> void:
	for f in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png("%s/%s-960.png" % [out, name])
	var canvas: Transform2D = arena.get_global_transform_with_canvas()
	for seat: int in seats:
		var feet: Vector2 = canvas * Vector2(arena.match_state.feet[seat])
		var crop := Rect2i(Vector2i(feet) - Vector2i(45, 75), Vector2i(90, 90)).intersection(
			Rect2i(Vector2i.ZERO, image.get_size()))
		var part := image.get_region(crop)
		part.resize(crop.size.x * ZOOM, crop.size.y * ZOOM, Image.INTERPOLATE_NEAREST)
		part.save_png("%s/%s-p%d-zoom.png" % [out, name, seat + 1])
	print("Saved ", name)


func _close() -> void:
	arena.queue_free()
	await process_frame


func _charge(seat: int, power: float, use_pow: bool) -> void:
	var s: Rules = arena.match_state
	s.active = seat
	if use_pow:
		s.rage[seat] = Rules.MAX_RAGE
		s.rage_armed = true
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	for f in 40:
		await process_frame
	arena.power = power


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "user://"
	root.size = Vector2i(960, 540)
	Rig.reduced_motion = false
	# 1. Idle: weapon slung on the back, both facings, male and female.
	await _open()
	await _shot("01-cho")
	await _close()
	for hair in ["hair_short", "hair_ponytail", "hair_tousled", "hair_swept", "hair_silver"]:
		await _open(hair)
		await _shot("02-toc-%s" % hair, [1])
		await _close()
	# 2. Charge, normal and Pow, both seats.
	for seat in 2:
		for use_pow in [false, true]:
			await _open()
			await _charge(seat, 0.7, use_pow)
			await _shot("03-tu-%s-p%d" % ["pow" if use_pow else "thuong", seat + 1], [seat])
			await _close()
	# 3. Fly (Bay): pick it, charge, then the throw frame by frame.
	for seat in 2:
		await _open()
		arena.match_state.active = seat
		arena._toggle_item(Rules.Item.TELEPORT)
		await _shot("04-bay-chon-p%d" % (seat + 1), [seat])
		await _charge(seat, 0.5, false)
		await _shot("04-bay-tu-p%d" % (seat + 1), [seat])
		arena._release_charge(arena.ChargeSource.BUTTON)
		for step in [2, 4, 6, 10, 16]:
			arena.set_physics_process(true)
			for k in step:
				await physics_frame
			arena.set_physics_process(false)
			await _shot("04-bay-nem-p%d-buoc%02d" % [seat + 1, step], [seat])
		await _close()
	quit()
