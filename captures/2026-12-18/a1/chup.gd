extends SceneTree

## SD-11 MB-22 A1: Cửa hàng mục Trang phục với Áo Tay đua (nam) và Áo Cổ động viên (nữ) mặc thử.
## XDG_DATA_HOME=<tạm> xvfb-run -a godot --path . --display-driver x11 --audio-driver Dummy \
##   --script res://captures/2026-12-18/a1/chup.gd -- "$PWD/captures/2026-12-18/a1"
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
	for pick in [["male", "shirt_nv1_rider"], ["female", "shirt_nv1_cheerleader"]]:
		Profile.save_loadout(Profile.load_profile(), {"weapon": Catalog.DEMO_DEFAULT_WEAPON, "frame": pick[0]})
		var lobby: Control = load("res://ui/lobby.tscn").instantiate()
		root.add_child(lobby)
		await process_frame
		lobby.player_menu.open("shop")
		await process_frame
		var shop = lobby.player_menu.shop
		shop._set_section("apparel")
		await process_frame
		shop._pick(pick[1])
		await _save("shop-%s" % pick[0])
		lobby.queue_free()
		await process_frame
	quit(0)
