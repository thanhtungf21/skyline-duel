extends SceneTree
## A4 R2 integration check: the four redrawn head items on the bag, character card and waiting room at
## 960 and 640, plus a FigureStage sheet of every hat × hair pairing. Run with a temporary XDG_DATA_HOME.
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const LOOKS := {
	"nam-ngan-kinh-mu": {"frame": "male", "hair": "hair_short", "glasses": "glasses_round", "hat": "hat_aviator"},
	"nu-bob-kinh": {"frame": "female", "hair": "hair_bob", "glasses": "glasses_round"},
}
var output := ""


class Sheet extends Control:
	var looks: Array = []
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#d9cdb4"))
		for index in looks.size():
			var rig = Rig.new(Catalog.fitting_look(looks[index]), Color.WHITE)
			var cell := Vector2(index * 120 + 60, 330)
			Stage.draw(self, rig, {"feet": cell, "scale": 4.2})


func _initialize() -> void:
	_run.call_deferred()


func _save(path: String, size: Vector2i) -> void:
	root.size = size
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(path + ".png")) == OK)
	print("saved ", path)


func _wear(look: Dictionary) -> void:
	var profile := Profile.load_profile()
	var gear := Profile.loadout(profile)
	for slot in ["hair", "glasses", "hat"]:
		gear.erase(slot)
	gear.merge(look, true)
	for slot in ["hair", "glasses", "hat"]:
		if gear.has(slot) and Profile.owned_count(profile, gear[slot]) == 0:
			profile.items.append(Profile.new_item(gear[slot]))
	assert(Profile.save_loadout(profile, gear) == OK)
	for slot in look:
		assert(Profile.loadout(Profile.load_profile()).get(slot) == look[slot], "%s not worn" % slot)


func _screens(name: String) -> void:
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	for page in ["bag", "person"]:
		lobby.player_menu.open(page)
		for size in [Vector2i(960, 540), Vector2i(640, 360)]:
			await _save("%s-%s-%d" % [page, name, size.x], size)
	lobby.queue_free()
	await process_frame
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 0
	root.add_child(hub)
	await process_frame
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("phong-%s-%d" % [name, size.x], size)
	hub.queue_free()
	await process_frame


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"))
	for name: String in LOOKS:
		_wear(LOOKS[name])
		await _screens(name)
	var sheet := Sheet.new()
	sheet.size = Vector2(960, 360)
	for frame in ["male", "female"]:
		for hair in ["", "hair_short", "hair_bob"]:
			sheet.looks.append(Catalog.clothing_parts("shirt_pilot").merged({"frame": frame, "hair": hair, "hat": "hat_aviator"}))
		sheet.looks.append(Catalog.clothing_parts("shirt_pilot").merged({"frame": frame, "hair": "hair_bob", "glasses": "glasses_round"}))
	root.add_child(sheet)
	await _save("doi-thao-phoi", Vector2i(960, 360))
	quit()
