extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the Workshop's Di chuyển tab in the game at 960×540 and 640×360:
## ready, one slot empty, short of Gold, identical weapons and after a swap. Uses an isolated profile directory.
## Run: tools/capture-script.sh res://tools/captures/sd11_forge_transfer.gd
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
	var ids: PackedStringArray = workshop._weapon_ids()
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		_seed(ids[0], 9, {"attack": 3, "defence": 1}, ids[1], 3, {"luck": 2}, 5000)
		workshop.profile = Profile.load_profile()
		workshop._switch(workshop.MODE_TRANSFER)
		workshop.transfer_a = ids[0]
		workshop.transfer_b = ids[1]
		workshop._build()
		await _shot("1-san-sang", size)
		workshop.transfer_b = ""
		workshop._build()
		await _shot("2-thieu-chon", size)
		workshop.transfer_b = ids[1]
		_seed(ids[0], 9, {"attack": 3, "defence": 1}, ids[1], 3, {"luck": 2}, 600)
		workshop.profile = Profile.load_profile()
		workshop._build()
		await _shot("3-thieu-vang", size)
		_seed(ids[0], 9, {"attack": 3, "defence": 1}, ids[1], 9, {"attack": 3, "defence": 1}, 5000)
		workshop.profile = Profile.load_profile()
		workshop._build()
		await _shot("4-giong-nhau", size)
		_seed(ids[0], 9, {"attack": 3, "defence": 1}, ids[1], 3, {"luck": 2}, 5000)
		workshop.profile = Profile.load_profile()
		workshop._build()
		workshop._transfer()
		await _frames(12)
		await _shot("5-thanh-cong", size)
	quit()


func _seed(a: String, la: int, ra: Dictionary, b: String, lb: int, rb: Dictionary, gold: int) -> void:
	Profile.update(func(data: Dictionary) -> Error:
		data.wallet.gold = gold
		var x := Profile.item_record(data, a)
		x.enhance_level = la
		x.enhance_xp = Stones.LEVEL_XP[la]
		x.composition = ra
		var y := Profile.item_record(data, b)
		y.enhance_level = lb
		y.enhance_xp = Stones.LEVEL_XP[lb]
		y.composition = rb
		return OK)


func _shot(name: String, size: Vector2i) -> void:
	await _frames(14)
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
