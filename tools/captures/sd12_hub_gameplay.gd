extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): hub and in-match HUD for a styling review.
## Run with tools/capture-script.sh res://tools/captures/sd12_hub_gameplay.gd [output-dir].
var out_dir := ""


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var hub = load("res://ui/hub.tscn").instantiate()
	root.add_child(hub)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("07-hub", size)
	hub.queue_free()
	await process_frame
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	root.add_child(arena)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("08-gameplay-dau-tran", size)
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	for i in 30:
		await physics_frame
	await _save("09-gameplay-tich-luc", Vector2i(960, 540))
	quit()


func _initialize() -> void:
	call_deferred("_run")
