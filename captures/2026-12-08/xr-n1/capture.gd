extends SceneTree

const Profile = preload("res://equipment/profile.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const HERE := "res://captures/2026-12-08/xr-n1"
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
	_stock()
	menu.open("forge")
	await _frames(6)
	screen = menu.workshop
	screen.target_id = "shirt_pilot"
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		_stock()
		await _show(Stones.key("attack", 4), "", Stones.LUCKY, "", "1-chua-dung-bua", size)
		await _show(Stones.key("attack", 4), Stones.LUCKY, Stones.LUCKY, "", "2-bua-25", size)
		await _show(Stones.key("attack", 3), Stones.LUCKY_50, Stones.LUCKY_50, "", "3-bua-50-cham-tran", size)
		await _show(Stones.key("defence", 1), Stones.LUCKY, Stones.LUCKY, "", "4-da-100-khong-ton-bua", size)
		await _show(Stones.key("attack", 1), Stones.LUCKY, Stones.LUCKY, "", "6-da-thap", size)
		await _show(Stones.key("attack", 4), Stones.LUCKY, Stones.LUCKY,
			"Thất bại. Áo Phi công giữ Công +2, mất 1 đá, 1 bùa và 320 Vàng.", "5-truot-mat-bua", size, 0)
	quit()


func _stock() -> void:
	Profile.update(func(data: Dictionary) -> Error:
		data.stones.clear()
		data.wallet.gold = 3000
		for family: String in ["attack", "defence", "agility", "luck"]:
			for tier in [1, 3, 4]:
				data.stones[Stones.key(family, tier)] = 3
		data.stones[Stones.LUCKY_15] = 2
		data.stones[Stones.LUCKY] = 4
		data.stones[Stones.LUCKY_50] = 1
		Profile.item_record(data, "shirt_pilot").composition = {"attack": 1}
		return OK)


func _show(stone: String, lucky: String, shown: String, result: String, name: String, size: Vector2i,
		banner := -1) -> void:
	screen.profile = Profile.load_profile()
	screen.mode = 1
	screen.stone_id = stone
	screen.lucky = lucky
	screen.shown_luck = shown
	screen._result = result
	screen._build()
	if banner >= 0:
		screen._show_banner(banner == 1)
	await _frames(14)
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [ProjectSettings.globalize_path(HERE), name, size.x])


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
