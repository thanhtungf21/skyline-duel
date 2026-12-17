extends SceneTree
## Exercise the real wardrobe in an isolated profile and capture the live screens.
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Sizes := [Vector2i(960, 540), Vector2i(640, 360)]
const Rider := ["shirt_nv1_rider", "hair_nv1_undercut", "glasses_nv1_shades"]
const Cheer := ["shirt_nv1_cheerleader", "face_nv1_cheer", "eyes_nv1_blue"]
const Helmet := "hat_nv1_fullface"

var failed := false
var render := true
var output := ""


func _initialize() -> void:
	_run.call_deferred()


func _check(pass_condition: bool, label: String) -> void:
	if not pass_condition:
		push_error(label)
		failed = true
	else:
		print("PASS ", label)


func _equip(bag: Control, id: String) -> void:
	bag.show_owned(id)
	_check(bag.visible_ids.has(id), "Túi shows " + id)
	bag._activate(true)
	var slot: String = Catalog.item(id).slot_type
	_check(Profile.loadout(Profile.load_profile()).get(slot) == id, "Equip and reload " + id)


func _save(screen: String) -> void:
	if not render:
		return
	for size in Sizes:
		root.size = size
		for frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		var path := output.path_join("%s-%d.png" % [screen, size.x])
		_check(shot != null and shot.get_size() == size and shot.save_png(path) == OK, path)


func _run() -> void:
	render = DisplayServer.get_name() != "headless"
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or FileAccess.file_exists(Profile.PATH):
		push_error("Expected a capture directory and an empty user profile.")
		quit(1)
		return
	output = args[0]
	_check(DirAccess.make_dir_recursive_absolute(output) == OK, "Output directory")
	var profile := Profile.load_profile()
	for id: String in Rider + Cheer + [Helmet]:
		_check(Profile.owned_count(profile, id) == 1, "Starter owns one " + id)
		_check(not Economy.can_forge(Catalog.item(id)), "Cosmetic stays out of Forge " + id)
		_check(Catalog.item_stats(id).is_empty(), "Cosmetic adds no stats " + id)
	var old_profile := profile.duplicate(true)
	old_profile.erase("nv1_granted")
	old_profile.items = old_profile.items.filter(func(record: Dictionary) -> bool:
		return not Catalog.item(record.item_id).get("avatar_only", false))
	var migrated := Profile._upgrade(old_profile)
	for id: String in Rider + Cheer + [Helmet]:
		_check(Profile.owned_count(migrated, id) == 1, "Existing profile receives one " + id)
	Profile._upgrade(migrated)
	_check(Profile.owned_count(migrated, Helmet) == 1, "Migration is idempotent")

	var fresh := {"weapon": Catalog.DEMO_DEFAULT_WEAPON}
	_check(Profile.save_loadout(profile, fresh) == OK, "Seed an isolated playtest")
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	menu.open("bag")
	for id: String in Rider:
		_equip(menu.browser, id)
	var rider: Dictionary = menu.browser.draft.duplicate()
	_check(Catalog.battle_look(rider) == Catalog.fitting_look(fresh), "NV1 uses the normal battle fallback")
	_check(Economy.weapon_config(rider) == Economy.weapon_config(fresh), "NV1 preserves weapon configuration")
	_check(Economy.gear_stats(Profile.load_profile(), rider) == Economy.gear_stats(profile, fresh),
		"NV1 keeps battle stats equal to the empty cosmetic slots")
	await _save("tui-nam-kinh")
	menu.open("person")
	await _save("nhan-vat-nam-kinh")
	menu.open("bag")
	_equip(menu.browser, Helmet)
	await _save("tui-nam-mu")
	menu.open("person")
	await _save("nhan-vat-nam-mu")
	menu.open("bag")
	_check(menu.browser.unequip_slot("hat"), "Unequip fullface via the bag")
	_check(Profile.loadout(Profile.load_profile()) == rider, "Removing fullface restores the saved eyewear and hair")

	var female := {"frame": "female", "weapon": "weapon_cannon"}
	_check(Profile.save_loadout(Profile.load_profile(), female) == OK, "Seed the female playtest")
	menu._accept_profile(Profile.load_profile())
	menu.browser.show_page(Profile.load_profile())
	for id: String in Cheer:
		_equip(menu.browser, id)
	var cheer: Dictionary = menu.browser.draft.duplicate()
	await _save("tui-nu")
	menu.open("person")
	await _save("nhan-vat-nu")
	menu.open("bag")
	for id: String in [Rider[1], Rider[2], Helmet]:
		_equip(menu.browser, id)
	await _save("tui-nu-mu-che-lop")
	_check(menu.browser.unequip_slot("hat"), "Remove fullface on the female avatar")
	var restored := Profile.loadout(Profile.load_profile())
	_check(restored.get("face") == Cheer[1] and restored.get("eyes") == Cheer[2]
		and restored.get("hair") == Rider[1] and restored.get("glasses") == Rider[2],
		"Fullface leaves all four equipped slots in the profile")
	await _save("tui-nu-go-mu")
	_check(not Catalog.fits(Cheer[0], "male") and not Catalog.fits(Rider[0], "female"), "Shirt body restrictions")
	_check(Profile.save_loadout(Profile.load_profile(), rider) == OK, "Save rider for the waiting room")
	lobby.queue_free()
	await process_frame
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 2
	root.add_child(hub)
	await process_frame
	hub.fighter_loadouts[1] = cheer
	hub.rigs[1].loadout = Catalog.fitting_look(cheer)
	await _save("phong-nam-kinh-va-nu")
	_check(Profile.save_loadout(Profile.load_profile(), rider.merged({"hat": Helmet})) == OK,
		"Save fullface for the waiting room")
	hub._menu_page_changed("home")
	await _save("phong-nam-mu-va-nu")
	hub.queue_free()
	await process_frame
	quit(1 if failed else 0)
