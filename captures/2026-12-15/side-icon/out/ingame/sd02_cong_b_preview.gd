extends SceneTree
## SD-02 · Cổng B bốn icon khóa: preview tạm trên worktree origin/dev đã vá lobby_hud.gd.
## Chụp Sảnh, Phòng chờ và trang Túi (dock 0,85) ở 960×540 và 640×360: khóa thường, khóa khi
## rê chuột/focus, và mở (màu đầy đủ).

const Hud = preload("res://ui/lobby_hud.gd")
const MENU = preload("res://ui/player_menu.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var output: String


func _init() -> void:
	_capture.call_deferred()


func _frames(count := 4) -> void:
	for frame in count:
		await process_frame


func _save(name: String, expected: Vector2i) -> void:
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	assert(picture.get_size() == expected, str(picture.get_size()))
	assert(picture.save_png(output.path_join(name + ".png")) == OK)
	print("saved ", name)


func _hover(control: Control) -> void:
	var at := root.get_final_transform() * (control.get_global_transform_with_canvas() * (control.size / 2.0))
	root.warp_mouse(at)
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	root.push_input(motion)


func _away() -> void:
	root.warp_mouse(Vector2(5, 5))
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(5, 5)
	root.push_input(motion)


func _unlock_dock(menu) -> void:
	for key in ["quest", "friends"]:
		var tile: Button = menu.toolbar[key]
		tile.disabled = false
		tile.material = null
		tile.queue_redraw()


func _unlock_side(menu) -> void:
	for index in range(MENU.SIDE.size()):
		var entry: Array = MENU.SIDE[index]
		var old: Button = menu.side_buttons[entry[0]]
		Hud.round_button(old.get_parent(), Vector2(918, 116 + 68 * index), entry[1], entry[2], Color(entry[3]), false)
		old.hide()


func _capture() -> void:
	output = OS.get_cmdline_user_args()[0]
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	_away()
	lobby.area_buttons.duel.release_focus()
	await create_timer(1.0).timeout
	var menu = lobby.player_menu

	for viewport_size: Vector2i in SIZES:
		root.size = viewport_size
		var w: int = viewport_size.x
		_away()
		await _frames()
		await _save("sanh-%d-1-khoa" % w, viewport_size)
		# Khóa khi rê: chuột trên Sự kiện; khóa khi focus: Nhiệm vụ giữ focus bàn phím.
		_away()
		menu.side_buttons["event"].grab_focus()
		await _frames()
		await _save("sanh-%d-2-re-su-kien" % w, viewport_size)
		menu.side_buttons["event"].release_focus()
		menu.hint.hide()
		_away()
		menu.side_buttons["ranking"].grab_focus()
		await _frames()
		await _save("sanh-%d-2-re-xep-hang" % w, viewport_size)
		menu.side_buttons["ranking"].release_focus()
		menu.hint.hide()
		_away()
		menu.toolbar["quest"].grab_focus()
		await _frames()
		await _save("sanh-%d-3-focus-nhiem-vu" % w, viewport_size)
		menu.toolbar["friends"].grab_focus()
		await _frames()
		await _save("sanh-%d-3-focus-ban-be" % w, viewport_size)
		menu.toolbar["friends"].release_focus()
		menu.hint.hide()

	# Trang Túi: dock thu 0,85 xuống dải dưới trang.
	menu.open_from_dock("bag")
	for viewport_size: Vector2i in SIZES:
		root.size = viewport_size
		_away()
		await _frames(6)
		await _save("trang-tui-%d-khoa" % viewport_size.x, viewport_size)
	menu.open_from_dock("bag")
	await _frames()

	_unlock_dock(menu)
	_unlock_side(menu)
	for viewport_size: Vector2i in SIZES:
		root.size = viewport_size
		_away()
		await _frames()
		await _save("sanh-%d-4-mo" % viewport_size.x, viewport_size)
	lobby.queue_free()
	await process_frame

	var room = load("res://ui/hub.tscn").instantiate()
	room.mode = 0
	root.add_child(room)
	await _frames()
	for viewport_size: Vector2i in SIZES:
		root.size = viewport_size
		_away()
		await _frames()
		await _save("phong-%d-1-khoa" % viewport_size.x, viewport_size)
		room.player_menu.toolbar["quest"].grab_focus()
		await _frames()
		await _save("phong-%d-3-focus-nhiem-vu" % viewport_size.x, viewport_size)
		room.player_menu.toolbar["quest"].release_focus()
		room.player_menu.hint.hide()
	_unlock_dock(room.player_menu)
	for viewport_size: Vector2i in SIZES:
		root.size = viewport_size
		await _frames()
		await _save("phong-%d-4-mo" % viewport_size.x, viewport_size)
	quit()
