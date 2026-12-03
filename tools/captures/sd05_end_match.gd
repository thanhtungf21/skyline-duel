extends SceneTree

## Capture SD-05 room and result states with tools/capture-script.sh.
const SIZES := [Vector2i(1600, 900), Vector2i(960, 540), Vector2i(640, 360)]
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
	room.fair_toggle.button_pressed = false
	await _save("02-phong-chi-so-that")
	room.queue_free()
	await process_frame
	var arena = load("res://battle/skyport.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.match_state.turn = 29
	arena._refresh_hud()
	await _save("02b-luot-29")
	arena.match_state.turn = 30
	arena._refresh_hud()
	await _save("03-luot-30")
	arena.hud.set_help_open(true)
	await _save("04-huong-dan-dau-hang")
	arena._surrender(0)
	arena.hud.show_rewards(arena.match_state)
	await _save("05-p1-dau-hang")
	arena.hud.close_rewards()
	arena._start_rules()
	arena.match_state.turn = 30
	arena.match_state.pass_turn()
	arena._refresh_hud()
	arena.hud.show_rewards(arena.match_state, 0, 1)
	await _save("06-hoa-30-luot")
	quit()


func _initialize() -> void:
	call_deferred("_run")
