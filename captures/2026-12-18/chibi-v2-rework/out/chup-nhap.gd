extends SceneTree
## Local capture fixture. No files in the catalog or asset tree are edited.
const Catalog = preload("res://equipment/catalog.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const Profile = preload("res://equipment/profile.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const SHIRT := "shirt_pilot"
const LAYER := "cheerleader"
const ITEMS := {"hair_short": "hair", "hair_bob": "hair", "hat_aviator": "hat", "glasses_round": "glasses"}
var output := ""

class CurrentFigure extends Control:
	var rig: RefCounted
	func _draw() -> void:
		Stage.draw(self, rig, {"feet": Vector2(400, 1535), "scale": 1.0 / Nv1.PIXEL})


func _initialize() -> void:
	_run.call_deferred()


func _save(path: String, size: Vector2i) -> void:
	root.size = size
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	assert(frame.get_size() == size)
	assert(frame.save_png(output.path_join(path + ".png")) == OK)
	print("saved ", path)


func _current_pieces() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.transparent_bg = true
	for id: String in ITEMS:
		for gender in ["male", "female"]:
			var figure := CurrentFigure.new()
			figure.rig = Rig.new(Catalog.fitting_look({"frame": gender, ITEMS[id]: id}), Color.WHITE)
			root.add_child(figure)
			await _save("r2/cu/%s-%s" % [id, gender], Vector2i(800, 1000))
			figure.free()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.transparent_bg = false


func _pilot(gender: String, sex: String) -> void:
	var dir := output.path_join("r1/shirt_pilot/ingame")
	var metadata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("layers.json")))
	var name := "ao-" + sex
	var sprite := Image.load_from_file(dir.path_join(name + ".png"))
	assert(not sprite.is_empty())
	assert(sprite.generate_mipmaps() == OK)
	var position: Array = metadata[name]
	var padded := Image.create_empty(693, 1076, false, Image.FORMAT_RGBA8)
	padded.blit_rect(sprite, Rect2i(Vector2i.ZERO, sprite.get_size()), Vector2i(int(position[0]) - 170, int(position[1]) - 485))
	assert(padded.generate_mipmaps() == OK)
	Nv1._textures[LAYER] = ImageTexture.create_from_image(padded)
	var gear := Catalog.clothing_parts(SHIRT).merged({"frame": gender, "weapon": Catalog.DEMO_DEFAULT_WEAPON})
	assert(Catalog.avatar_items(gear).shirt.avatar_layer == LAYER)
	var profile := Profile.load_profile()
	for id: String in [gear.shirt, gear.pants, gear.boots]:
		if Profile.owned_count(profile, id) == 0:
			profile.items.append(Profile.new_item(id))
	assert(Profile.save_loadout(profile, gear) == OK)
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	for page in ["bag", "person", "shop"]:
		lobby.player_menu.open(page)
		if page == "shop":
			var shop = lobby.player_menu.shop
			shop._set_section("apparel")
			shop._set_query("Phi công")
			shop._pick(SHIRT)
			assert(shop.rig.loadout.get("shirt") == SHIRT)
		for size in [Vector2i(960, 540), Vector2i(640, 360)]:
			await _save("r1/shirt_pilot/ingame/%s-%s-%d" % [page, sex, size.x], size)
	lobby.queue_free()
	await process_frame
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 0
	root.add_child(hub)
	await process_frame
	assert(hub.rigs[0].loadout.get("shirt") == SHIRT)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("r1/shirt_pilot/ingame/phong-%s-%d" % [sex, size.x], size)
	hub.queue_free()
	await process_frame


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"))
	DirAccess.make_dir_recursive_absolute(output.path_join("r2/cu"))
	await _current_pieces()
	Catalog._definitions[SHIRT] = Catalog.item(SHIRT).merged({"avatar_only": true, "avatar_layer": LAYER}, true)
	var offers: Array = Catalog.DATA.data.offers
	offers.push_front({"item_id": SHIRT, "price": 0, "section": "apparel"})
	await _pilot("male", "nam")
	await _pilot("female", "nu")
	quit()
