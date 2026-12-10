extends SceneTree

## Capture scenario (cổng B), SD-15 Pha E: the real bag with 16 worn slots, hat +12, shirt +8 and
## weapon +8, the item menu open beside a cell, and the May mắn and grid-cell tooltips.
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
	await _save("01-tui-trang-phuc", Vector2i(960, 540))
	await _save("01-tui-trang-phuc", Vector2i(640, 360))
	browser._choose(1)
	await _save("02-menu-mon", Vector2i(960, 540))
	browser._set_bag_tab("weapons")
	browser.show_owned("weapon_cannon")
	await _save("03-tui-vu-khi-menu", Vector2i(960, 540))
	browser._set_bag_tab("props")
	await _save("04-tui-dao-cu", Vector2i(960, 540))
	browser._set_bag_tab("clothes")
	browser.show_page(Profile.load_profile())
	root.size = Vector2i(960, 540)
	await _hover(browser.stat_values.luck.get_meta("caption"))
	await _save("05-tooltip-may-man", Vector2i(960, 540))
	await _hover(browser.cards[0])
	await _save("06-tooltip-mon", Vector2i(960, 540))
	await _hover(browser.locked_tiles[3])
	await _save("07-tooltip-o-khoa", Vector2i(960, 540))
	var file := FileAccess.open(Profile.PATH, FileAccess.WRITE)
	file.store_string(backup)
	file.close()
	quit()


func _initialize() -> void:
	call_deferred("_run")
