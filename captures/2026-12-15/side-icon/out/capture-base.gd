extends SceneTree

const Hud = preload("res://ui/lobby_hud.gd")
const MENU = preload("res://ui/player_menu.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var output: String


func _init() -> void:
	_capture.call_deferred()


func _save(viewport: Viewport, name: String, expected: Vector2i) -> void:
	await RenderingServer.frame_post_draw
	var picture := viewport.get_texture().get_image()
	assert(picture.get_size() == expected, str(picture.get_size()))
	assert(picture.save_png(output.path_join(name + ".png")) == OK)


func _capture() -> void:
	output = OS.get_cmdline_user_args()[0]
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	root.warp_mouse(Vector2(280, 5))
	lobby.area_buttons.duel.release_focus()
	await create_timer(1.0).timeout
	var menu = lobby.player_menu
	var fixtures := _fixtures()
	await _save(fixtures, "hud", Vector2i(80, 64))
	fixtures.queue_free()

	for viewport_size in SIZES:
		root.size = viewport_size
		for frame in 4:
			await process_frame
		await _save(root, "hien-tai-%d" % viewport_size.x, viewport_size)

	_hide_dock_art(menu)
	var plates: Array[Node2D] = []
	for key in ["event", "ranking"]:
		var button: Button = menu.side_buttons[key]
		button.self_modulate.a = 0.0
		var plate := Node2D.new()
		button.add_child(plate)
		button.move_child(plate, 0)
		plates.append(plate)
		plate.use_parent_material = true
		var color := Color(MENU.SIDE[0 if key == "event" else 1][3])
		plate.draw.connect(_round_plate.bind(plate, Vector2(28, 24), color))

	for viewport_size in SIZES:
		root.size = viewport_size
		for frame in 4:
			await process_frame
		for plate in plates:
			plate.hide()
		await _save(root, "tran-%d" % viewport_size.x, viewport_size)
		for plate in plates:
			plate.show()
		await _save(root, "tron-%d" % viewport_size.x, viewport_size)
	lobby.queue_free()
	await process_frame
	var room = load("res://ui/hub.tscn").instantiate()
	room.mode = 0
	root.add_child(room)
	await process_frame
	_hide_dock_art(room.player_menu)
	for viewport_size in SIZES:
		root.size = viewport_size
		for frame in 4:
			await process_frame
		await _save(root, "phong-%d" % viewport_size.x, viewport_size)
	quit()


func _hide_dock_art(menu: Control) -> void:
	for key in ["quest", "friends"]:
		var button: Button = menu.toolbar[key]
		button.self_modulate.a = 0.0
		var shadow := Node2D.new()
		button.add_child(shadow)
		button.move_child(shadow, 0)
		shadow.draw.connect(func() -> void:
			shadow.draw_circle(Vector2(35, 41), 14.0, Color(0, 0, 0, 0.18), true, -1, true))


func _round_plate(canvas: CanvasItem, center: Vector2, color: Color) -> void:
	canvas.draw_circle(center + Vector2(0, 2), 23, Hud.SHADOW, true, -1, true)
	Hud.disc(canvas, center, 22, Hud.BRASS, 2.2)
	Hud.disc(canvas, center, 18, color, 1.4)
	canvas.draw_arc(center, 14.5, PI * 1.1, PI * 1.6, 12, Color(1, 1, 1, 0.45), 2.4, true)


func _fixtures() -> SubViewport:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(80, 64)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var canvas := Node2D.new()
	viewport.add_child(canvas)
	canvas.draw.connect(func() -> void:
		# Oversample the original Godot lock artwork for both sizes and the study sheet.
		canvas.draw_set_transform(Vector2(40, 32), 0, Vector2(3, 3))
		Hud.disc(canvas, Vector2.ZERO, 8.5, Color("#5b4a3c"), 1.6)
		Hud.glyph(canvas, "lock", Vector2(40, 30.5), 2.55))
	return viewport
