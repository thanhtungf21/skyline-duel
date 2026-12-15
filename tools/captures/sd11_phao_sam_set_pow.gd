extends SceneTree

## Capture scenario: Pháo and Sấm Sét Pow (three shots), the +ST ring on beam shots and the Pow
## blast, on Cầu Vồng. WEAPON=cannon|lightning. Real flights, plus a blast staged next to the shooter
## because the real impact lands off camera.
## Run with tools/capture-script.sh res://tools/captures/sd11_phao_sam_set_pow.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")

var out_dir := ""
var weapon := "cannon"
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
		l.weapon = "weapon_" + weapon
		arena.fighter_loadouts.append(l)
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()


func _steps(count: int) -> void:
	arena.set_physics_process(true)
	for step in range(count):
		await physics_frame
	arena.set_physics_process(false)


func _shot(name: String, use_pow: bool, boost: bool) -> void:
	await _open()
	if use_pow:
		arena.match_state.rage[0] = Rules.MAX_RAGE
		arena.match_state.rage_armed = true
	if boost:
		arena._toggle_item(Rules.Item.DAMAGE_30)
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.5
	await _steps(30)
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _steps(14)
	await _save(name + "-bay")
	arena.queue_free()
	await process_frame


func _stage_blast(name: String, pow_shot: bool, time_left: float) -> void:
	await _open()
	arena.set_physics_process(false)
	var feet: Vector2 = arena.match_state.feet[0]
	arena.blasts.append({"point": feet + Vector2(70, -20), "time": time_left, "color": Color(1.0, 0.78, 0.45),
		"id": weapon, "crater": 17, "terrain_hit": true, "pow": pow_shot})
	await _save(name)
	arena.queue_free()
	await process_frame


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	if OS.get_environment("WEAPON") != "":
		weapon = OS.get_environment("WEAPON")
	root.size = Vector2i(960, 540)
	for reduced in [false, true]:
		Rig.reduced_motion = reduced
		var tag := "giam-" if reduced else ""
		await _shot(tag + "01-thuong", false, false)
		await _shot(tag + "02-pow", true, false)
		await _shot(tag + "03-st", false, true)
		await _stage_blast(tag + "04-no-thuong", false, 0.22)
		await _stage_blast(tag + "05-no-pow-dau", true, 0.30)
		await _stage_blast(tag + "06-no-pow-giua", true, 0.20)
		await _stage_blast(tag + "07-no-pow-cuoi", true, 0.08)
	quit()
