extends SceneTree
## A6 integration check: a fresh profile (Pilot starter) and a female profile in the Pilot shirt, on the
## bag, character card and waiting room at 960 and 640. Run with a temporary XDG_DATA_HOME.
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


func _screens(sex: String) -> void:
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	for page in ["bag", "person"]:
		lobby.player_menu.open(page)
		for size in [Vector2i(960, 540), Vector2i(640, 360)]:
			await _save("%s-%s-%d" % [page, sex, size.x], size)
	lobby.queue_free()
	await process_frame
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 0
	root.add_child(hub)
	await process_frame
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("phong-%s-%d" % [sex, size.x], size)
	hub.queue_free()
	await process_frame


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"))
	var profile := Profile.load_profile()
	assert(Profile.loadout(profile).get("shirt") == "shirt_pilot")
	await _screens("nam")
	var female := Profile.loadout(profile)
	female.frame = "female"
	assert(Profile.save_loadout(Profile.load_profile(), female) == OK)
	assert(Profile.loadout(Profile.load_profile()).get("shirt") == "shirt_pilot")
	await _screens("nu")
	quit()
