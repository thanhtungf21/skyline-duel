extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the Workshop's equipment grid filter (Nón, Áo, Kính, Vũ khí) on Cường hóa and Hợp thành at 960×540. Uses an isolated profile directory.
## Run: tools/capture-script.sh res://tools/captures/sd11_forge_loc_loai.gd
const Profile = preload("res://equipment/profile.gd")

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
	root.size = Vector2i(960, 540)
	DisplayServer.window_set_size(Vector2i(960, 540))
	for mode in [0, 1]:
		for slot in ["hat", "glasses", "weapon"]:
			workshop.profile = Profile.load_profile()
			workshop._switch(mode)
			workshop._choose_filter(slot)
			await _frames(14)
			root.get_texture().get_image().save_png("%s/m%d-%s.png" % [out_dir, mode, slot])
	quit()


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
