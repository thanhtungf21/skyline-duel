extends SceneTree

const Profile = preload("res://equipment/profile.gd")
const HERE := "res://captures/2026-12-09/di-chuyen-concept"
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
	var ids: PackedStringArray = screen._weapons()
	print("weapons: ", ids)
	var a := ids[0]
	var b := ids[1]
	var c := ids[2] if ids.size() > 2 else ids[0]
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		_seed(a, 9, {"attack": 3, "defence": 1}, b, 3, {"luck": 2}, 5000)
		await _show("1-san-sang", size, a, b)
		await _show("2-thieu-chon", size, a, "")
		await _show("3-thieu-vang", size, a, b, "", -1, 600)
		await _show("4-giong-nhau", size, a, c, "", -1, 5000, true)
		_seed(a, 3, {"luck": 2}, b, 9, {"attack": 3, "defence": 1}, 3400)
		await _show("5-thanh-cong", size, a, b, "Đã đổi: %s +3 · %s +9. Trừ 1.800 Vàng." % [screen._target_name(a), screen._target_name(b)], 1)
	quit()


func _seed(a: String, la: int, ra: Dictionary, b: String, lb: int, rb: Dictionary, gold: int) -> void:
	Profile.update(func(data: Dictionary) -> Error:
		data.gold = gold
		var x := Profile.item_record(data, a)
		x.enhance_level = la
		x.composition = ra
		var y := Profile.item_record(data, b)
		y.enhance_level = lb
		y.composition = rb
		return OK)


func _show(name: String, size: Vector2i, a: String, b: String, result := "", banner := -1, gold := -1, same := false) -> void:
	if gold >= 0:
		Profile.update(func(data: Dictionary) -> Error:
			data.gold = gold
			return OK)
	if same:
		Profile.update(func(data: Dictionary) -> Error:
			var x := Profile.item_record(data, a)
			var y := Profile.item_record(data, b)
			y.enhance_level = x.enhance_level
			y.composition = x.composition.duplicate()
			return OK)
	screen.profile = Profile.load_profile()
	screen.mode = 3
	screen.slot_a = a
	screen.slot_b = b
	screen._result = result
	screen._build()
	if banner >= 0:
		screen._show_banner(true)
	await _frames(14)
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [ProjectSettings.globalize_path(HERE), name, size.x])


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
