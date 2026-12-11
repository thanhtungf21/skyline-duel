extends SceneTree

## Capture scenario (docs/workflow/screenshots.md), SD-11 gate B: the forge material icons (enhancement stones,
## Hợp thành stones and charms) loaded from a captures/ folder before they are copied into art/items/stones/.
## Shoots the Workshop's Cường hóa, Hợp thành and Dung luyện tabs, the Bag's Đạo cụ tab and the Shop's
## Đạo cụ section at 960×540 and 640×360. Uses an isolated profile so the player's own profile is never touched.
## Run with the Xvfb command in MEMORY.md:
## ... --script res://tools/captures/sd11_material_icons.gd -- <output-dir> <icon-dir>
const Profile = preload("res://equipment/profile.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const S = preload("res://ui/player_ui.gd")

var out_dir := "user://captures"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		out_dir = args[0]
	if args.size() > 1:
		S.material_preview_dir = args[1]
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Capture/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	DirAccess.make_dir_recursive_absolute(out_dir)
	Profile.load_profile()
	Profile.update(func(data: Dictionary) -> Error:
		for family: String in Stones.FAMILIES:
			for tier in range(1, Stones.MAX_TIER + 1):
				data.stones[Stones.key(family, tier)] = 9 - tier
		data.stones[Stones.LUCKY_15] = 3
		data.stones[Stones.LUCKY] = 2
		data.stones[Stones.LUCKY_50] = 1
		data.stones[Stones.PROTECT] = 2
		data.wallet.gold = 2000
		return OK)
	change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene")))
	await scene_changed
	await _frames(10)
	var menu = current_scene.player_menu
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		DisplayServer.window_set_size(size)
		menu.open("forge")
		await _frames(6)
		var workshop = menu.workshop
		workshop._switch(0)
		workshop.stone_id = Stones.key("enhance", 5)
		workshop.quantity = 2
		workshop.lucky = Stones.LUCKY_50
		workshop.protect = true
		workshop._build()
		await _shot("1-cuong-hoa", size)
		workshop._switch(1)
		await _shot("2-hop-thanh", size)
		workshop._switch(2)
		workshop._choose_stone(Stones.key("enhance", 4))
		await _shot("3-dung-luyen-70", size)
		workshop._choose_stone(Stones.key("attack", 1))
		await _shot("3-dung-luyen", size)
		menu.open("bag")
		await _frames(6)
		menu.browser._set_bag_tab("props")
		await _shot("4-tui-dao-cu", size)
		menu.open("shop")
		await _frames(6)
		menu.shop._set_section("items")
		await _shot("5-cua-hang-dao-cu", size)
		menu.shop._set_chip("charm")
		await _shot("6-cua-hang-bua", size)
	quit()


func _shot(name: String, size: Vector2i) -> void:
	await _frames(6)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])


func _frames(count: int) -> void:
	for frame in count:
		await process_frame
