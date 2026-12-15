extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): Cannon and Lightning beam shots on the default map,
## normal and Pow, full and reduced motion, in flight and at impact; then Freeze and Teleport
## ammo to show they keep their own look. Uses the real match rules for flight and impact.
## Run with tools/capture-script.sh res://tools/captures/sd11_dan_tia.gd [output-dir].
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
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	root.size = Vector2i(960, 540)


func _open(weapon: String) -> void:
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.map_id = 1
	arena.fair_mode = false
	var first := Catalog.starter()
	first.weapon = "weapon_" + weapon
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()


func _fire(use_pow: bool, item := -1) -> void:
	if use_pow:
		arena.match_state.rage[0] = Rules.MAX_RAGE
		arena.match_state.rage_armed = true
	if item >= 0:
		arena._toggle_item(item)
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.45
	arena._release_charge(arena.ChargeSource.KEYBOARD)


func _steps(count: int, until_impact := false) -> void:
	arena.set_physics_process(true)
	for step in range(count):
		await physics_frame
		if until_impact and not arena.blasts.is_empty():
			break
	arena.set_physics_process(false)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	root.size = Vector2i(960, 540)
	for weapon in ["cannon", "lightning"]:
		for reduced in [false, true]:
			for use_pow in [false, true]:
				Rig.reduced_motion = reduced
				await _open(weapon)
				_fire(use_pow)
				var name := "%s-%s%s" % [weapon, "giam" if reduced else "thuong", "-pow" if use_pow else ""]
				await _steps(30)
				print("CHECK ", name, " flights=", arena.match_state.flights.size())
				await _save(name + "-bay")
				await _steps(400, true)
				await _save(name + "-cham")
				arena.queue_free()
				await process_frame
	Rig.reduced_motion = false
	for case in [["bang", Rules.Item.FREEZE], ["bay", Rules.Item.TELEPORT]]:
		await _open("cannon")
		_fire(false, case[1])
		await _steps(30)
		await _save(case[0] + "-dang-bay")
		arena.queue_free()
		await process_frame
	quit()
