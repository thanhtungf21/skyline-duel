extends SceneTree
## Bag Character tab with Lực chiến: saved outfit, then a try-on that changes it.
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
var out_dir := ""

func _initialize() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	call_deferred("_run")

func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Capture/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	Profile.load_profile()
	change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	await scene_changed
	for i in 10: await process_frame
	var menu = current_scene.player_menu
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		menu.open("bag")
		for i in 6: await process_frame
		var browser = menu.browser
		browser._set_bag_tab("clothes")
		await _shot("1-da-luu", size)
		for id: String in browser.visible_ids:
			browser.show_owned(id)
			if not browser.power_delta.text.is_empty(): break
		print("power ", browser.power_label.text, " ", browser.power_delta.text, " ", browser.detail_compare.get_parsed_text())
		await _shot("2-chon-mon", size)
		menu.open("person")
	quit()

func _shot(name: String, size: Vector2i) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])
