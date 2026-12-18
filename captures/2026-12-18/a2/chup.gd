extends SceneTree
## A2 evidence. Run with XDG_DATA_HOME set to a scratch dir so the real profile is untouched.
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
var out := ""

func _initialize() -> void:
	_run.call_deferred()

func _save(name: String, sizes: Array) -> void:
	for s in sizes:
		root.size = s
		for i in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out.path_join("%s-%d.png" % [name, s.x]))
		print("saved ", name, " ", s.x)

func _cell(label: String, lo: Dictionary, hidden := PackedStringArray()) -> Dictionary:
	var rig := Rig.new(Catalog.fitting_look(lo), Color.WHITE)
	rig.hidden = hidden
	return {"label": label, "rig": rig}

func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	print("profile at ", ProjectSettings.globalize_path(Profile.PATH))
	var grid: Control = load("res://captures/2026-12-18/a2/luoi.gd").new()
	grid.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pilot := Catalog.clothing_parts("shirt_pilot")
	grid.cells = [
		_cell("Nam trống", {}),
		_cell("Nữ trống", {"frame": "female"}),
		_cell("Nam áo PC cũ+mũ+tóc", pilot.merged({"hat": "hat_aviator", "hair": "hair_short"})),
		_cell("Nữ tóc Bob+kính tròn", {"frame": "female", "hair": "hair_bob", "glasses": "glasses_round"}),
		_cell("Set Phi công", {"outfit": "outfit_male_pilot"}),
		_cell("Set Nhẫn Giả Gió", {"outfit": "outfit_male_wind_ninja"}),
		_cell("NV1 Tay đua", {"shirt": "shirt_nv1_rider", "hair": "hair_nv1_undercut", "glasses": "glasses_nv1_shades"}),
		_cell("NV1 Cổ động viên", {"frame": "female", "shirt": "shirt_nv1_cheerleader", "face": "face_nv1_cheer", "eyes": "eyes_nv1_blue"}),
		_cell("NV1 mũ trùm", {"hat": "hat_nv1_fullface"}),
		_cell("Nam mũ cũ, tóc trống", {"hat": "hat_aviator"}),
		_cell("Ẩn Set (áo trống)", {"outfit": "outfit_male_pilot", "hair": "hair_short"}, PackedStringArray(["outfit"])),
		_cell("Ẩn mũ+kính", pilot.merged({"hat": "hat_aviator", "glasses": "glasses_round"}), PackedStringArray(["hat", "glasses"])),
	]
	root.add_child(grid)
	await _save("luoi", [Vector2i(1440, 760)])
	grid.queue_free()
	await process_frame
	for g in ["male", "female"]:
		if g == "female":
			Profile.save_loadout(Profile.load_profile(), {"weapon": Catalog.DEMO_DEFAULT_WEAPON, "frame": "female"})
		var lobby: Control = load("res://ui/lobby.tscn").instantiate()
		root.add_child(lobby)
		await process_frame
		var pages := ["person", "bag", "shop"] if g == "male" else ["bag"]
		for page in pages:
			lobby.player_menu.open(page)
			await _save("%s-%s" % [page, g], [Vector2i(960, 540), Vector2i(640, 360)])
		lobby.queue_free()
		await process_frame
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 2
	root.add_child(hub)
	await process_frame
	await _save("phong-female", [Vector2i(960, 540), Vector2i(640, 360)])
	quit(0)
