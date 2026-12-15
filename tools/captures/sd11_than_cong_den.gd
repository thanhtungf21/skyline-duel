extends SceneTree

## Capture scenario: the cast-iron cannon (Lựu Đạn) on Cầu Vồng, rest, draw, aim, both shots, facing left.
## Run with tools/capture-script.sh res://tools/captures/sd11_than_cong_den.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
var out_dir := ""
var arena

func _initialize() -> void:
	call_deferred("_run")

func _save(name: String) -> void:
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		arena.queue_redraw()
		for frame in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])
	root.size = Vector2i(960, 540)

func _open() -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = 2
	arena.fair_mode = false
	for seat in 2:
		var l := Catalog.starter(seat)
		l.weapon = "weapon_grenade"
		arena.fighter_loadouts.append(l)
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()

func _steps(count: int, until_impact := false) -> void:
	arena.set_physics_process(true)
	for step in range(count):
		await physics_frame
		if until_impact and not arena.blasts.is_empty():
			break
	arena.set_physics_process(false)

func _look_blast() -> void:
	await _steps(5)
	if not arena.blasts.is_empty():
		arena.camera_hold = 0.0
		arena.camera_center = arena._clamp_center(arena.blasts[0].point + Vector2(0, -30))
		arena._apply_camera()


## Impact staged next to the shooter: the real hit lands at the map edge, off the camera.
func _stage_blast(name: String, pow_shot: bool, time_left: float) -> void:
	await _open()
	arena.set_physics_process(false)
	var feet: Vector2 = arena.match_state.feet[0]
	arena.blasts.append({"point": feet + Vector2(70, -20), "time": time_left, "color": Color(1.0, 0.78, 0.45),
		"id": "grenade", "crater": 47, "terrain_hit": true, "pow": pow_shot})
	await _save(name)
	arena.queue_free()
	await process_frame


func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	for reduced in [false, true]:
		Rig.reduced_motion = reduced
		var tag := "giam-" if reduced else ""
		await _open()
		await _frames(10)
		await _save(tag + "01-nghi")
		arena.angle = 45.0
		arena._start_charge(arena.ChargeSource.KEYBOARD)
		arena.power = 0.5
		await _steps(8)
		await _save(tag + "02-nang")
		await _steps(30)
		await _save(tag + "03-ngam-45")
		arena.angle = 78.0
		await _look_blast()
		await _save(tag + "04-ngam-78")
		arena.angle = 45.0
		arena._release_charge(arena.ChargeSource.KEYBOARD)
		await _steps(6)
		await _save(tag + "05-nha-bom")
		await _steps(25)
		await _save(tag + "06-bom-bay")
		await _steps(1500, true)
		await _look_blast()
		await _save(tag + "07-bom-cham")
		arena.queue_free()
		await process_frame
		await _open()
		arena.match_state.rage[0] = Rules.MAX_RAGE
		arena.match_state.rage_armed = true
		arena.angle = 45.0
		arena._start_charge(arena.ChargeSource.KEYBOARD)
		arena.power = 0.5
		await _steps(30)
		arena._release_charge(arena.ChargeSource.KEYBOARD)
		await _steps(6)
		await _save(tag + "08-nha-pow")
		await _steps(25)
		await _save(tag + "09-ngu-loi-bay")
		await _steps(1500, true)
		await _look_blast()
		await _save(tag + "10-ngu-loi-cham")
		arena.queue_free()
		await process_frame
	for reduced in [false, true]:
		Rig.reduced_motion = reduced
		var tag := "giam-" if reduced else ""
		await _stage_blast(tag + "15-no-bom-giua", false, 0.22)
		await _stage_blast(tag + "16-no-ngu-loi-dau", true, 0.30)
		await _stage_blast(tag + "17-no-ngu-loi-giua", true, 0.20)
		await _stage_blast(tag + "18-no-ngu-loi-cuoi", true, 0.08)
	# +ST ring on the bomb
	Rig.reduced_motion = false
	await _open()
	arena._toggle_item(Rules.Item.DAMAGE_30)
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.5
	await _steps(30)
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _steps(12)
	await _save("13-bom-st-bay")
	await _steps(1500, true)
	await _look_blast()
	await _save("14-bom-st-cham")
	arena.queue_free()
	await process_frame
	# facing left: seat 1 shoots
	Rig.reduced_motion = false
	await _open()
	arena.match_state.active = 1
	arena._snap_camera()
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.5
	await _steps(30)
	await _save("11-quay-trai-ngam")
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _steps(25)
	await _save("12-quay-trai-bay")
	quit()
