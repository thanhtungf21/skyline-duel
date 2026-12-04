extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-12 GM-11 wide field, scrolling camera and 10-column minimap.
## Run with tools/capture-script.sh res://tools/captures/sd12_camera_minimap.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
var out_dir := ""


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _steps(arena, count: int) -> void:
	for i in count:
		await physics_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")

	var arena = load("res://battle/rainbow.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	root.add_child(arena)
	arena.match_state.wind = 0.0
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("01-cau-vong-ngam", size)

	# Look at the opponent with V, then from the minimap.
	arena._toggle_peek()
	await _steps(arena, 90)
	await _save("02-xem-doi-thu", Vector2i(960, 540))
	arena._toggle_peek()
	await _steps(arena, 90)

	# A 45° shot in flight: the camera leads the bullet.
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.47
	arena._release_charge(arena.ChargeSource.BUTTON)
	await _steps(arena, 55)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("03-dan-bay", size)
	for i in 400:
		if arena.match_state.phase != Rules.Phase.FLIGHT:
			break
		await physics_frame
	await _steps(arena, 4)
	await _save("04-diem-no", Vector2i(960, 540))
	await _steps(arena, 120)
	await _save("05-luot-ke", Vector2i(960, 540))
	arena.queue_free()
	await process_frame

	for scene in ["res://battle/skyport.tscn", "res://battle/rooftop.tscn"]:
		var other = load(scene).instantiate()
		root.add_child(other)
		var name := "06-ben-may" if "skyport" in scene else "07-mai-nha"
		await _save(name, Vector2i(960, 540))
		if "skyport" in scene:
			other.hud.set_help_open(true)
			await _save("08-huong-dan", Vector2i(960, 540))
		other.queue_free()
		await process_frame
	quit()


func _initialize() -> void:
	call_deferred("_run")
