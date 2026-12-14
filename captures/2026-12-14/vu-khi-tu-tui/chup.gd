extends SceneTree

## Room after the weapon picker left (2026-12-14): weapon worn, and no weapon worn (Bắt đầu locked).
## Does not write the profile: the "no weapon" case clears P1's weapon in the room only.
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	for mode in [0, 2, 1]:
		var hub: Control = load("res://ui/hub.tscn").instantiate()
		hub.mode = mode
		root.add_child(hub)
		await process_frame
		await _save("%d-co-vu-khi" % mode)
		hub.fighter_loadouts[0].erase("weapon")
		hub._refresh()
		await _save("%d-chua-vu-khi" % mode)
		hub.queue_free()
		await process_frame
	quit()
