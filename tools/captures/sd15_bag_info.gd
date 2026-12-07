extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): Bag tabs and Person page for the SD-15 review.
## Run with tools/capture-script.sh res://tools/captures/sd15_bag_info.gd [output-dir].
var out_dir := ""


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	menu.open("person")
	await _save("01-nhan-vat", Vector2i(960, 540))
	await _save("01-nhan-vat", Vector2i(640, 360))
	menu.open("bag")
	for tab in ["clothes", "weapons", "props"]:
		menu.browser._set_bag_tab(tab)
		await _save("02-tui-%s" % tab, Vector2i(960, 540))
		if tab == "weapons":
			menu.browser.show_owned("weapon_cannon")
			await _save("02-tui-weapons-cannon", Vector2i(960, 540))
			await _save("02-tui-weapons-cannon", Vector2i(640, 360))
			menu.browser.show_owned("weapon_standard")
	await _save("02-tui-props", Vector2i(640, 360))
	menu.browser._set_bag_tab("clothes")
	await _save("03-tui-clothes", Vector2i(640, 360))
	# D9: choosing a garment that raises a stat shows the arrows before wearing; wearing saves it.
	var browser = menu.browser
	for id in browser.visible_ids:
		browser.show_owned(id)
		if browser.detail_compare.text.contains(browser.BAG_UP.to_html(false)):
			break
	await _save("05-tui-dang-chon", Vector2i(960, 540))
	browser._activate(true)
	await _save("06-tui-da-mac", Vector2i(960, 540))
	await _save("06-tui-da-mac", Vector2i(640, 360))
	# Final checklist: empty search and an expired item, both at the narrow size too.
	browser.search.text = "zzz"
	browser._set_query("zzz")
	await _save("07-tui-tim-khong-thay", Vector2i(960, 540))
	await _save("07-tui-tim-khong-thay", Vector2i(640, 360))
	browser.search.text = ""
	browser._set_query("")
	for record in browser.profile.items:
		if record is Dictionary and str(record.get("item_id", "")).begins_with("glasses"):
			record.expires_at = int(Time.get_unix_time_from_system()) - 60
			browser.show_owned(record.item_id)
			break
	await _save("08-tui-het-han", Vector2i(960, 540))
	await _save("08-tui-het-han", Vector2i(640, 360))
	browser._set_bag_tab("weapons")
	await _save("09-vu-khi", Vector2i(960, 540))
	browser._set_bag_tab("props")
	browser.search.text = "zzz"
	browser._set_query("zzz")
	await _save("10-dao-cu-trong", Vector2i(640, 360))
	browser.search.text = ""
	browser._set_query("")
	menu.open("shop")
	await _save("04-cua-hang", Vector2i(960, 540))
	await _save("04-cua-hang", Vector2i(640, 360))
	menu.close_page()
	menu.open("forge")
	await _save("11-xuong", Vector2i(960, 540))
	menu.workshop._switch(menu.workshop.MODE_NAMES.size() - 1)
	await _save("11-xuong-ghep", Vector2i(960, 540))
	await _save("11-xuong-ghep", Vector2i(640, 360))
	menu.close_page()
	menu.open("settings")
	await _save("12-cai-dat", Vector2i(960, 540))
	await _save("12-cai-dat", Vector2i(640, 360))
	quit()


func _initialize() -> void:
	call_deferred("_run")
