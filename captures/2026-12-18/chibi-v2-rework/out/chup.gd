extends SceneTree
## Scratch captures through the current A2 FigureStage and Bag.
const Catalog = preload("res://equipment/catalog.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const Profile = preload("res://equipment/profile.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
var out := ""

class OldPilot extends Control:
	var rig: RefCounted
	func _draw() -> void:
		Stage.draw(self, rig, {"feet": Vector2(600, 1560), "scale": 1.0 / Nv1.PIXEL})

func _initialize() -> void:
	_run.call_deferred()

func _save(name: String, dimensions: Vector2i) -> void:
	root.size = dimensions
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	assert(frame.get_size() == dimensions)
	assert(frame.save_png(out.path_join(name + ".png")) == OK)

func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.transparent_bg = true
	var pilot := Catalog.clothing_parts("shirt_pilot")
	for gender in ["male", "female"]:
		var figure := OldPilot.new()
		figure.rig = Rig.new(Catalog.fitting_look(pilot.merged({"frame": gender})), Color.WHITE)
		root.add_child(figure)
		await _save("r1/ao-cu-" + gender, Vector2i(1200, 1800))
		figure.free()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.transparent_bg = false
	var draft := {
		"weapon": Catalog.DEMO_DEFAULT_WEAPON,
		"shirt": "shirt_nv1_rider",
		"glasses": "glasses_nv1_shades",
	}
	var profile := Profile.load_profile()
	for id: String in [draft.shirt, draft.glasses]:
		if Profile.owned_count(profile, id) == 0:
			profile.items.append(Profile.new_item(id))
	assert(Profile.save_loadout(profile, draft) == OK)
	assert(Profile.loadout(Profile.load_profile()).get("shirt") == draft.shirt)
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("bag")
	for version in ["truoc", "sau"]:
		for layer in ["rider", "shades"]:
			var art := Image.load_from_file(out.path_join("r0/" + version + "/" + layer + ".png"))
			assert(not art.is_empty())
			assert(art.generate_mipmaps() == OK)
			Nv1._textures[layer] = ImageTexture.create_from_image(art)
		root.propagate_call("queue_redraw")
		await _save("r0/tui-" + version + "-640", Vector2i(640, 360))
	quit()
