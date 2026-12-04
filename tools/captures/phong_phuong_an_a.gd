extends SceneTree

## Capture the 1v1 room after option A (rule switch, item strip, versus card) with tools/capture-script.sh.
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var room = load("res://ui/hub.tscn").instantiate()
	root.add_child(room)
	await _save("01-phong-cong-bang")
	room._set_fair_mode(false)
	room._set_duel_items(false)
	await _save("02-chi-so-that-tat-dao-cu")
	room._set_fair_mode(true)
	room._set_duel_items(true)
	room._open_intro()
	room._intro_tween.kill()
	room.intro.modulate.a = 1.0
	for stage in room.intro.get_meta("stages"):
		stage.position = stage.get_meta("home")
	await _save("03-man-doi-dau")
	quit()


func _initialize() -> void:
	call_deferred("_run")
