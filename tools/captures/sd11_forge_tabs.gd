extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the Workshop's new tab strip in the game at 960×540 and 640×360:
## Cường hóa, Khảm nạm (Sắp có), Dát vàng (Sắp có) and Di chuyển. Uses an isolated profile directory.
## Run: tools/capture-script.sh res://tools/captures/sd11_forge_tabs.gd
const Profile = preload("res://equipment/profile.gd")
const Stones = preload("res://equipment/forge_stones.gd")

var out_dir := "user://captures"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out_dir = args[0]
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Capture/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	DirAccess.make_dir_recursive_absolute(out_dir)
	Profile.load_profile()
	change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	await scene_changed
	await _frames(10)
	var menu = current_scene.player_menu
	menu.open("forge")
	await _frames(6)
	var workshop = menu.workshop
	var weapon: String = workshop._weapon_ids()[0]
	Profile.update(func(data: Dictionary) -> Error:
		var record := Profile.item_record(data, weapon)
		record.enhance_level = 9
		record.enhance_xp = Stones.LEVEL_XP[9]
		return OK)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		for pair in [["1-cuong-hoa", 0], ["2-kham-nam", workshop.MODE_INLAY], ["3-dat-vang", workshop.MODE_GILD], ["4-di-chuyen", workshop.MODE_TRANSFER]]:
			workshop.profile = Profile.load_profile()
			workshop.target_id = weapon
			workshop._switch(pair[1])
			await _frames(14)
			root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, pair[0], size.x])
	quit()


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
