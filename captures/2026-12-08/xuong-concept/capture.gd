extends SceneTree

const Profile = preload("res://equipment/profile.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const HERE := "res://captures/2026-12-08/xuong-concept"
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
	var a1 := Stones.key("attack", 3)
	var m1 := Stones.key("enhance", 1)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		_stock(12)
		await _show(1, a1, "", "hop-thanh-1-san-sang", size)
		await _show(1, a1, "Hợp thành trượt. Giữ Công +2, mất 1 đá và 240 Vàng.", "hop-thanh-3-truot", size, 0)
		await _show(1, Stones.key("attack", 1), "", "hop-thanh-4-da-thap", size)
		Profile.update(func(data: Dictionary) -> Error:
			Profile.item_record(data, "shirt_pilot").composition = {"attack": 3}
			data.stones[a1] -= 1
			return OK)
		await _show(1, a1, "Thành công! Áo Phi công: Công +2 → +6.", "hop-thanh-2-thanh-cong", size, 1)
		await _show(2, m1, "", "dung-luyen-1-san-sang", size)
		Profile.update(func(data: Dictionary) -> Error:
			data.stones[m1] -= 4
			data.stones[Stones.key("enhance", 2)] += 1
			return OK)
		await _show(2, m1, "Thành công! Nhận 1 Đá cường hóa cấp 2.", "dung-luyen-2-thanh-cong", size, 1)
		_stock(2)
		await _show(2, m1, "", "dung-luyen-3-thieu-da", size)
		_stock(0)
		await _show(1, "", "", "hop-thanh-5-kho-trong", size)
		await _show(2, "", "", "dung-luyen-4-kho-trong", size)
	quit()


func _stock(amount: int) -> void:
	Profile.update(func(data: Dictionary) -> Error:
		data.stones.clear()
		data.gold = 3000
		if amount > 0:
			for family: String in Stones.FAMILIES:
				for tier in [1, 2, 3, 5]:
					data.stones[Stones.key(family, tier)] = amount if tier == 1 else mini(amount, 6 - tier)
		var record := Profile.item_record(data, "shirt_pilot")
		record.composition = {"attack": 1}
		return OK)


func _show(mode: int, stone: String, result: String, name: String, size: Vector2i, banner := -1) -> void:
	screen.profile = Profile.load_profile()
	screen.mode = mode
	screen.stone_id = stone
	screen._result = result
	screen._build()
	if banner >= 0:
		screen._show_banner(banner == 1)
	await _frames(14)
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [ProjectSettings.globalize_path(HERE), name, size.x])


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
