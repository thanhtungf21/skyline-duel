extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-11 garment thumbnails in Bag, Shop and Forge.
## Run with tools/capture-script.sh res://tools/captures/sd11_thumbnail_ao.gd [output-dir].
var out_dir := ""


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _both(name: String) -> void:
	await _save(name, Vector2i(960, 540))
	await _save(name, Vector2i(640, 360))


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	menu.open("bag")
	menu.browser.show_owned("outfit_male_pilot")
	await _both("01-tui-set")
	menu.browser.show_owned("shirt_utility")
	await _both("02-tui-ao")
	menu.open("shop")
	await _both("03-cua-hang-noi-bat")
	menu.shop._set_section("apparel")
	await _both("04-cua-hang-trang-phuc")
	menu.open("forge")
	await _both("05-xuong")
	quit()
