extends SceneTree

## Capture scenario (cổng A): weapon rank border on bag slots and the ring around the figure at +0, +4, +8, +12.
## Run with tools/capture-script.sh res://tools/captures/sd11_hang_vu_khi.gd [output-dir].
const Profile = preload("res://equipment/profile.gd")
const WEAPON := "weapon_cannon"
const Stones = preload("res://equipment/forge_stones.gd")

var out_dir := ""


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	for level in [0, 4, 8, 12]:
		Profile.update(func(data: Dictionary) -> Error:
			var record := Profile.item_record(data, WEAPON)
			if record.is_empty():
				record = {"item_id": WEAPON}
				data.items.append(record)
			record.enhance_level = level
			record.enhance_xp = Stones.LEVEL_XP[level]
			return OK)
		menu.open("person")
		menu.browser.show_page(Profile.load_profile())
		for size in [Vector2i(960, 540), Vector2i(640, 360)]:
			root.size = size
			for i in 12:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/nhan-vat-%d-%d.png" % [out_dir, level, size.x])
		menu.open("bag")
		menu.browser.show_page(Profile.load_profile())
		menu.browser._set_bag_tab("weapons")
		for size in [Vector2i(960, 540), Vector2i(640, 360)]:
			root.size = size
			for i in 12:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/tui-%d-%d.png" % [out_dir, level, size.x])
		# Motion strip: bubbles rising and fading at +8, strikes coming and going at +12.
		if level >= 8:
			root.size = Vector2i(960, 540)
			for shot in 8:
				for i in 5:
					await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/chuyen-dong-%d-%d.png" % [out_dir, level, shot])
	quit()


func _initialize() -> void:
	call_deferred("_run")
