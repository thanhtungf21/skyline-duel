extends SceneTree

## Capture scenario (cổng B), SD-15 Pha F: the bag laid out on concept 02 with hat +12, shirt +8 and
## weapon +8, the item menu open beside a cell, each storage tab, the Ẩn switches (hat and Set
## hidden) and the May mắn, grid-cell and locked-slot tooltips.
## Run: tools/capture-script.sh res://tools/captures/sd15_tui_ingame.gd [output-dir]
## The profile file is copied first and put back at the end, so the levels set here do not stay.
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stones = preload("res://equipment/forge_stones.gd")

var out_dir := ""


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])


## Moves the mouse onto `control` and waits for its tooltip.
func _hover(control: Control) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = control.get_global_rect().get_center()
	motion.global_position = motion.position
	root.push_input(motion)
	for i in 50:
		await process_frame


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var backup := FileAccess.get_file_as_string(Profile.PATH)
	var loadout := Profile.loadout(Profile.load_profile())
	Profile.update(func(data: Dictionary) -> Error:
		for pair in [[loadout.get("hat", ""), 12], [loadout.get("shirt", ""), 8], ["weapon_cannon", 8]]:
			var record := Profile.item_record(data, pair[0])
			if not record.is_empty():
				record.enhance_level = pair[1]
				record.enhance_xp = Stones.LEVEL_XP[pair[1]]
		return OK)
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	menu.open("bag")
	var browser = menu.browser
	browser.show_page(Profile.load_profile())
	await _save("01-tui-trang-bi", Vector2i(960, 540))
	await _save("01-tui-trang-bi", Vector2i(640, 360))
	browser.show_owned("weapon_cannon")
	await _save("02-menu-vu-khi", Vector2i(960, 540))
	browser._set_bag_tab("props")
	await _save("03-tui-dao-cu", Vector2i(960, 540))
	browser._set_bag_tab("fashion")
	await _save("04-tui-thoi-trang", Vector2i(960, 540))
	browser._choose(1)
	await _save("05-menu-thoi-trang", Vector2i(960, 540))
	var hidden: PackedStringArray = Profile.hidden_slots(Profile.load_profile())
	browser.detail_open = false
	browser._place_detail()
	browser.hide_checks.hat.button_pressed = true
	browser.hide_checks.outfit.button_pressed = true
	await _save("06-an-mu-set", Vector2i(960, 540))
	await _save("06-an-mu-set", Vector2i(640, 360))
	Profile.save_hidden_slots(hidden)
	browser._set_bag_tab("gear")
	browser.show_page(Profile.load_profile())
	root.size = Vector2i(960, 540)
	await _hover(browser.stat_values.luck.get_meta("caption"))
	await _save("07-tooltip-may-man", Vector2i(960, 540))
	await _hover(browser.cards[0])
	await _save("08-tooltip-mon", Vector2i(960, 540))
	await _hover(browser.locked_tiles[3])
	await _save("09-tooltip-o-khoa", Vector2i(960, 540))
	await _hover(browser.hide_checks.hat)
	await _save("10-tooltip-an-mu", Vector2i(960, 540))
	var file := FileAccess.open(Profile.PATH, FileAccess.WRITE)
	file.store_string(backup)
	file.close()
	quit()


func _initialize() -> void:
	call_deferred("_run")
