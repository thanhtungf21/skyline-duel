extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the weapon fit editor for each weapon, then
## one simulated drag of the hand handle to prove the handles move the art.
## Run with tools/capture-script.sh res://tools/captures/sd11_weapon_fit_editor.gd [output-dir].

var out_dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String) -> void:
	root.size = Vector2i(960, 540)
	for frame in range(6):
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s.png" % [out_dir, name]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	var editor = load("res://tools/weapon_fit_editor.tscn").instantiate()
	root.add_child(editor)
	await process_frame
	for index in range(editor.ids.size()):
		editor._select(index)
		await _save("chinh-sung-%02d-%s" % [index + 1, editor.ids[index]])
	editor._select(editor.ids.find("cannon"))
	await _save("keo-truoc")
	var hand: Vector2 = editor._handles(2).filter(func(h): return h.key == "hand")[0].at
	editor.dragging = "hand"
	editor._drag(hand + Vector2(-20, 10))
	editor.dragging = ""
	await _save("keo-sau")
	print("cannon fit after drag: ", editor.WeaponArt.fit.get("cannon"))
	quit()
