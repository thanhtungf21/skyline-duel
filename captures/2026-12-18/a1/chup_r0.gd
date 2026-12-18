extends SceneTree

## SD-11 MB-22 A1: Túi và Phòng chờ sau khi tích hợp nét R0 (Áo Tay đua, Kính râm).
## XDG_DATA_HOME=<tạm> xvfb-run -a godot --path . --display-driver x11 --audio-driver Dummy \
##   --script res://captures/2026-12-18/a1/chup_r0.gd -- "$PWD/captures/2026-12-18/a1"
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")

var out := ""


func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	call_deferred("_run")


func _save(name: String) -> void:
	for s in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = s
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out.path_join("%s-%d.png" % [name, s.x]))
		print("saved ", name, " ", s.x)


func _run() -> void:
	Profile.update(func(data: Dictionary) -> Error:
		for id: String in ["shirt_nv1_rider", "glasses_nv1_shades"]:
			if Profile.item_record(data, id).is_empty():
				data.items.append(Profile.new_item(id))
		return OK)
	Profile.save_loadout(Profile.load_profile(), {"weapon": Catalog.DEMO_DEFAULT_WEAPON, "frame": "male",
		"shirt": "shirt_nv1_rider", "glasses": "glasses_nv1_shades"})
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("bag")
	await _save("r0-tui")
	lobby.queue_free()
	await process_frame
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 2
	root.add_child(hub)
	await process_frame
	await _save("r0-phong")
	quit(0)
