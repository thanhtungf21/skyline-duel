extends SceneTree

## Capture lobby motion frames (SD-02 MOTION): intro, then ambient frames 0 / 2 s / 4 s apart.
## Run with tools/capture-script.sh res://tools/captures/sd02_sanh_chuyen_dong.gd [output-dir].


func _init() -> void:
	_run.call_deferred()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := "%s/%s.png" % [out_dir, name]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


var out_dir := ""


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	root.size = Vector2i(960, 540)
	root.add_child(load("res://ui/lobby.tscn").instantiate())
	await create_timer(0.2).timeout
	await _shot("1-vao-man-0.2s")
	await create_timer(1.2).timeout
	await _shot("2-on-dinh-1.4s")
	await create_timer(2.0).timeout
	await _shot("3-sau-3.4s")
	await create_timer(2.0).timeout
	await _shot("4-sau-5.4s")
	quit()
