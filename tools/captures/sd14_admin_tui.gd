extends SceneTree

## Admin panel tabs: Hồ sơ, and Túi in its three modes (SD-14), on a throwaway profile.
## Run with tools/capture-script.sh res://tools/captures/sd14_admin_tui.gd [output-dir].
var out_dir := ""


func _initialize() -> void:
	_run.call_deferred()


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
	out_dir = OS.get_cmdline_user_args()[0]
	var Profile = load("res://equipment/profile.gd")
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Capture/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.toggle_admin()
	var panel = lobby.admin_panel
	await _both("01-ho-so")
	panel._set_tab(1)
	panel._select("outfit_male_pilot")
	await _both("02-tui-gui")
	panel.bag_search.text = "bach ho"
	panel._rebuild_list()
	panel._select("stone_luck_3")
	panel.bag_qty.value = 25
	await _both("03-tui-gui-tim-da")
	panel.bag_search.text = "zzz"
	panel._rebuild_list()
	await _both("04-tui-gui-khong-khop")
	panel.bag_search.text = ""
	panel._set_mode(panel.MODE_REMOVE)
	panel._select("stone_enhance_1")
	panel.bag_qty.value = 3
	panel._do_action()
	await _both("05-tui-xoa-cho-xac-nhan")
	panel._select("hair_bob")
	await _both("06-tui-xoa-tu-cap-lai")
	panel._set_mode(panel.MODE_ENHANCE)
	panel._select("weapon_lightning")
	panel._step(1)
	panel._step(1)
	panel._step(1)
	await _both("07-tui-cuong-hoa")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	quit()
