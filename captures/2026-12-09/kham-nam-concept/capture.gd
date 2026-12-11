extends SceneTree

const Profile = preload("res://equipment/profile.gd")
const HERE := "res://captures/2026-12-09/kham-nam-concept"
var screen: Control
var menu


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Capture/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	Profile.load_profile()
	change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	await scene_changed
	await _frames(10)
	menu = current_scene.player_menu
	menu.open("forge")
	await _frames(6)
	var old: Control = menu.workshop
	screen = load(HERE + "/concept.gd").new()
	screen.position = old.position
	old.get_parent().add_child(screen)
	old.hide()
	screen.profile = Profile.load_profile()
	screen.weapon = screen._weapons()[0]
	Profile.update(func(data: Dictionary) -> Error:
		var x := Profile.item_record(data, screen.weapon)
		x.enhance_level = 9
		return OK)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		for pair in [["1-cuong-hoa", 0], ["2-kham-nam", 2], ["3-dat-vang", 3]]:
			screen.profile = Profile.load_profile()
			screen.mode = pair[1]
			screen._build()
			await _frames(14)
			root.get_texture().get_image().save_png("%s/%s-%d.png" % [ProjectSettings.globalize_path(HERE), pair[0], size.x])
	quit()


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
