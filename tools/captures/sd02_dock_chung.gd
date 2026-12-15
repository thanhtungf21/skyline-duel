extends SceneTree

## Capture the shared six-tile dock over every page it serves (docs/design/hub-and-hud.md, "Thanh dock
## trên các trang"): Lobby and Room, each with the bag, shop, forge and character pages open, then
## Khiêu chiến with P2's buttons on its seat card.
## Run with tools/capture-script.sh res://tools/captures/sd02_dock_chung.gd [output-dir].
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const PAGES := ["bag", "shop", "forge", "person"]
var out_dir := ""


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


func _pages(scene: Control, prefix: String) -> void:
	await _save("%s-00-home" % prefix)
	for index in PAGES.size():
		scene.player_menu.open_from_dock(PAGES[index])
		await _save("%s-%02d-%s" % [prefix, index + 1, PAGES[index]])
	scene.player_menu.close_page()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	await _pages(lobby, "sanh")
	lobby.queue_free()
	await process_frame
	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 0
	root.add_child(hub)
	await process_frame
	await _pages(hub, "phong")
	# Phase 6: focus ring on a tile, then the room searching with the dock locked and its reason shown.
	scene_focus(hub.player_menu.toolbar.bag)
	await _save("phong-05-focus")
	hub.state.search_seconds = 999.0
	hub._on_main_pressed()
	await process_frame
	scene_focus(hub.player_menu.toolbar.shop)
	await _save("phong-06-khoa")
	hub.queue_free()
	await process_frame
	# Six-tile dock (2026-12-15): Khiêu chiến moves P2's Đổi đội and Chuẩn bị onto P2's seat card.
	var challenge: Control = load("res://ui/hub.tscn").instantiate()
	challenge.mode = 2
	root.add_child(challenge)
	await process_frame
	await _save("khieu-chien-00-home")
	challenge.guest_ready_button.pressed.emit()
	await _save("khieu-chien-01-p2-san-sang")
	quit()


func scene_focus(tile: Control) -> void:
	tile.grab_focus()
	await process_frame


func _initialize() -> void:
	_run.call_deferred()
