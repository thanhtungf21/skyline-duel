extends SceneTree
## SD-02 · Bốn icon khóa (Nhiệm vụ, Bạn bè, Sự kiện, Xếp hạng) sau tích hợp. Chụp Sảnh, Phòng chờ
## và trang Túi (dock 0,85) ở 960×540 và 640×360: khóa thường và khóa khi focus (thẻ "Sắp có").
## Chạy: tools/capture-script.sh res://tools/captures/sd02_icon_khoa.gd [thư-mục-ra]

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


func _away() -> void:
	root.warp_mouse(Vector2(5, 5))
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(5, 5)
	root.push_input(motion)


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
		# Focus bàn phím: cùng is_hot và thẻ "Sắp có" như rê chuột.
		_away()
		menu.side_buttons["event"].grab_focus()
		await _frames()
		await _save("sanh-%d-2-focus-su-kien" % w, viewport_size)
		menu.side_buttons["event"].release_focus()
		menu.hint.hide()
		_away()
		menu.side_buttons["ranking"].grab_focus()
		await _frames()
		await _save("sanh-%d-2-focus-xep-hang" % w, viewport_size)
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
	quit()
