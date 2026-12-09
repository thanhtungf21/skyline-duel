extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the Workshop's Cường hóa tab laid out after gunny-online,
## at 960×540 and 640×360: the bench at rest, with two stones and both charms, after a hit and after a miss.
## Uses an isolated profile directory so the player's own profile is never touched.
## Run with the Xvfb command in MEMORY.md: ... --script res://tools/captures/sd11_forge_enhance.gd -- <output-dir>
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
	Profile.update(func(data: Dictionary) -> Error:
		data.stones[Stones.key("enhance", 1)] = 12
		data.stones[Stones.key("enhance", 3)] = 4
		data.stones[Stones.key("enhance", 5)] = 2
		data.stones[Stones.LUCKY_15] = 3
		data.stones[Stones.LUCKY_50] = 1
		var armour := Profile.item_record(data, "shirt_pilot")
		if not armour.is_empty():
			armour.enhance_level = 3
			armour.enhance_xp = Stones.LEVEL_XP[3]
		return OK)
	change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	await scene_changed
	await _frames(10)
	var menu = current_scene.player_menu
	menu.open("forge")
	await _frames(6)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		var workshop = menu.workshop
		workshop._build()
		await _shot("1-trang-bi", size)
		workshop.enhance_stones.assign([Stones.key("enhance", 1), Stones.key("enhance", 3), Stones.key("enhance", 5)])
		workshop.lucky = Stones.LUCKY_50
		workshop.protect = true
		workshop._build()
		await _shot("2-da-va-bua", size)
		workshop.lucky = ""
		workshop.protect = false
		workshop.enhance_stones.assign([Stones.key("enhance", 5)])
		workshop._build()
		workshop._press_enhance()
		await _frames(12)
		await _shot("3-ket-qua", size)
		workshop._build()
		workshop._show_banner(false)
		await _frames(12)
		await _shot("4-that-bai", size)
		Profile.update(func(data: Dictionary) -> Error:
			data.stones[Stones.PROTECT] = 1
			return OK)
		workshop.profile = Profile.load_profile()
		workshop.enhance_stones.assign([Stones.key("enhance", 1)])
		workshop.protect = true
		workshop.continuous = true
		workshop._build()
		workshop._press_enhance()
		await _frames(80)
		await _shot("5-dung-lien-tuc", size)
		workshop.continuous = false
	quit()


func _shot(name: String, size: Vector2i) -> void:
	await _frames(4)
	var image := root.get_texture().get_image()
	image.save_png("%s/%s-%d.png" % [out_dir, name, size.x])


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
