extends SceneTree

## Capture the reworked waiting room (docs/design/room-rework.md) in each state of the main button.
## Run with tools/capture-script.sh res://tools/captures/sd02_phong_cho.gd [output-dir].
const Room = preload("res://ui/room_state.gd")
const Profile = preload("res://equipment/profile.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""


func _save(name: String, sizes := SIZES) -> void:
	for size in sizes:
		root.size = size
		for frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


func _room(mode: int) -> Control:
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = mode
	root.add_child(hub)
	await process_frame
	return hub


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var hub := await _room(0)
	await _save("01-don-bat-dau")
	hub.state.start()
	hub.state.search_seconds = 999.0
	hub.state.searched = 42.0
	await _save("02-don-dang-tim")
	hub.state.search_seconds = 0.0
	await process_frame
	hub.state.countdown = 99.0
	await _save("03-don-vao-tran", [SIZES[0]])
	hub.queue_free()
	await process_frame

	hub = await _room(2)
	await _save("04-kc-cho-p2")
	hub.state.set_ready(1, true)
	await _save("05-kc-san-sang")
	hub.purchase_seat = 1
	hub._refresh()
	await _save("06-kc-tui-p2-khoa")
	hub.purchase_seat = 0
	hub.state.set_ready(1, false)
	hub.state.switch_team(1)
	await _save("07-kc-doi-trong")
	hub.queue_free()
	await process_frame

	# SD-02 phase 1 evidence: the configuration panel with one carried item per side and its cost.
	hub = await _room(2)
	hub._add_purchase(hub.SHOP_ITEMS[0])
	hub.purchase_seat = 1
	hub._add_purchase(hub.SHOP_ITEMS[1])
	hub.purchase_seat = 0
	hub.state.set_ready(1, true)
	hub._refresh()
	await _save("12-kc-cau-hinh-du-chi")
	hub.queue_free()
	await process_frame

	hub = await _room(1)
	await _save("08-phong-tap", [SIZES[0]])
	hub.queue_free()
	await process_frame

	# SD-02 phase 5: the lobby dock in the room opens its pages over the room (bag, then character card).
	hub = await _room(0)
	hub.player_menu.toolbar.bag.pressed.emit()
	await _save("13-don-mo-tui")
	hub.player_menu.close_page()
	hub.player_menu.person_tile.pressed.emit()
	await _save("14-don-mo-nhan-vat")
	hub.queue_free()
	await process_frame

	# SD-02 1.3: a full carry bag, then a room with no weapon worn (in memory only, the profile is untouched).
	hub = await _room(2)
	for item in hub.SHOP_ITEMS:
		hub._add_purchase(item)
	await _save("09-kc-tui-day")
	hub.fighter_loadouts[0].erase("weapon")
	hub._refresh()
	await _save("10-chua-co-vu-khi")
	hub.queue_free()
	await process_frame

	# SD-02 1.5: a wallet short of the bags' cost. A throwaway profile holds 50 gold so the real
	# profile is never touched; it is removed after the shot.
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Capture/%s" % Profile.new_id())
	DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir())
	Profile.update(_fifty_gold)
	hub = await _room(2)
	for item in hub.SHOP_ITEMS.slice(0, 2):
		hub._add_purchase(item)
	hub.guest_ready_button.pressed.emit()
	await _save("11-kc-thieu-vang")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit()


func _fifty_gold(profile: Dictionary) -> Error:
	profile.wallet.gold = 50
	return OK


func _initialize() -> void:
	call_deferred("_run")
