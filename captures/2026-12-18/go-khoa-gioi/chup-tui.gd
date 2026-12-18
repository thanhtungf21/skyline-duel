extends SceneTree
## Unisex note (2026-12-18): a female profile with the male Pilot Set, the bag menu and the shop card
## at 960 and 640. Run with a temporary XDG_DATA_HOME.
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
var output := ""


func _initialize() -> void:
	_run.call_deferred()


func _save(path: String, size: Vector2i) -> void:
	root.size = size
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(path + ".png")) == OK)
	print("saved ", path)


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"))
	var profile := Profile.load_profile()
	for id in ["outfit_male_pilot", "shirt_nv1_rider"]:
		if Profile.owned_count(profile, id) == 0:
			profile.items.append(Profile.new_item(id))
	var gear := Profile.loadout(profile)
	gear.frame = "female"
	gear.outfit = "outfit_male_pilot"
	assert(Profile.save_loadout(profile, gear) == OK)
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("bag")
	var bag: Control = lobby.player_menu.browser
	await _save("tui-truoc", Vector2i(960, 540))
	bag.show_owned("shirt_nv1_rider")
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("tui-ao-tay-dua-%d" % size.x, size)
	lobby.player_menu.open("shop")
	var shop: Control = lobby.player_menu.shop
	shop._show_info(shop.close_button, "shirt_nv1_rider")
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("cua-hang-ao-tay-dua-%d" % size.x, size)
	shop._show_info(shop.close_button, "outfit_male_wind_ninja")
	await _save("cua-hang-set-ninja-960", Vector2i(960, 540))
	quit()
