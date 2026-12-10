extends SceneTree

## Capture the lobby dock (bare icons) in normal, focused and pressed states at both sizes.
## Run with tools/capture-script.sh res://tools/captures/sd02_dock_trang_thai.gd [output-dir].
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]


func _init() -> void:
	_run.call_deferred()


func _docks(node: Node, found: Array) -> void:
	if node is Button and node.size == Vector2(70, 62):
		found.append(node)
	for child in node.get_children():
		_docks(child, found)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var lobby: Node = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	for size in SIZES:
		root.size = size
		for frame in 12:
			await process_frame
		var found: Array = []
		_docks(lobby, found)
		print("dock buttons: ", found.size())
		for state in ["thuong", "focus", "chon"]:
			for button in found:
				button.release_focus()
				button.button_pressed = false
			if state == "focus" and found.size() > 1:
				found[1].grab_focus()
			elif state == "chon" and found.size() > 2:
				found[2].set_pressed_no_signal(true)
			for frame in 4:
				await process_frame
			await RenderingServer.frame_post_draw
			var path := "%s/dock-%s-%d.png" % [out_dir, state, size.x]
			root.get_texture().get_image().save_png(path)
			print("Saved ", path)
	quit()
