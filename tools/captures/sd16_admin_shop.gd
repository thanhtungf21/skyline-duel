extends SceneTree

## Shop stones up to tier 5 and the reworked admin panel (SD-16, SD-14), on a throwaway profile.
## Run with tools/capture-script.sh res://tools/captures/sd16_admin_shop.gd [output-dir].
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


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var Profile = load("res://equipment/profile.gd")
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Capture/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	await _save("01-sanh-nut-admin", Vector2i(960, 540))
	await _save("01-sanh-nut-admin", Vector2i(640, 360))
	lobby.toggle_admin()
	lobby.admin_panel.supply_picker.select(5)
	lobby.admin_panel._set_balance()
	await _save("02-bang-quan-tri", Vector2i(960, 540))
	await _save("02-bang-quan-tri", Vector2i(640, 360))
	lobby.admin_panel.close()
	lobby.player_menu.open("shop")
	var shop = lobby.player_menu.shop
	shop._set_section("items")
	shop._set_chip("enhance")
	await _save("03-da-cuong-hoa", Vector2i(960, 540))
	shop._set_chip("attribute")
	shop._change_page(1)
	shop._pick("stone_attack_5")
	await _save("04-da-hop-thanh-trang-2", Vector2i(960, 540))
	await _save("04-da-hop-thanh-trang-2", Vector2i(640, 360))
	shop._set_chip("box")
	shop._hide_info()
	await _save("05-hom-ruong-chia", Vector2i(960, 540))
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	quit()
