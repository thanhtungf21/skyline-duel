extends SceneTree
## Capture the existing avatar and its backing, with no Nimbus code in the game.
const Stage = preload("res://equipment/figure_stage.gd")
const Rank = preload("res://equipment/gear_rank.gd")
const Bag = preload("res://ui/equipment.gd")
var out: String
var metrics := {}


func _initialize() -> void:
	_main.call_deferred()


func _frame() -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw


func _save(viewport: Viewport, name: String) -> void:
	viewport.get_texture().get_image().save_png(out.path_join(name + ".png"))


func _capture(key: String, panel: Control, rig: RefCounted, fit: Dictionary, options: Dictionary,
		back: Callable, bounds: Rect2, slot := Rect2()) -> void:
	await _frame()
	_save(root, key + "-that")
	for connection in panel.draw.get_connections():
		panel.draw.disconnect(connection.callable)
	panel.draw.connect(back)
	panel.queue_redraw()
	await _frame()
	_save(root, key + "-nen")

	var ratio := float(root.size.x) / 960.0
	var view := SubViewport.new()
	view.size = root.size
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var canvas := Node2D.new()
	view.add_child(canvas)
	var local_pos := panel.get_global_transform_with_canvas().origin
	canvas.position = local_pos * ratio
	canvas.scale = Vector2.ONE * ratio
	var render := func() -> void:
		rig.draw(canvas, fit.feet, options.get("facing", 1.0), options.get("angle", 26.0),
			fit.scale, options)
	canvas.draw.connect(render)
	await _frame()
	_save(view, key + "-avatar")
	if key == "tui":
		canvas.draw.disconnect(render)
		for front in [false, true]:
			var bolts := func() -> void:
				for index in Rank.STRIKES:
					Rank._strike(canvas, fit.feet, 50.0 * fit.scale, 1.48, index, front)
			canvas.draw.connect(bolts)
			canvas.queue_redraw()
			await _frame()
			_save(view, "set-" + ("truoc" if front else "sau"))
			canvas.draw.disconnect(bolts)
	view.queue_free()
	var feet: Vector2 = local_pos + fit.feet
	var frame := Rect2(local_pos + bounds.position, bounds.size)
	metrics[key] = {
		"feet": [feet.x * ratio, feet.y * ratio],
		"scale": fit.scale * ratio,
		"frame": [frame.position.x * ratio, frame.position.y * ratio, frame.size.x * ratio, frame.size.y * ratio],
		"slot": [slot.position.x * ratio, slot.position.y * ratio, slot.size.x * ratio, slot.size.y * ratio],
	}


func _main() -> void:
	out = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await _frame()
	var menu: Control = lobby.player_menu
	menu.open_from_dock("bag")
	await _frame()
	var bag: Control = menu.browser
	var panel: Control = bag.preview
	bag.set_process(false)
	var area := Rect2(Vector2.ZERO, panel.size)
	var fit := Stage.layout(area, 4.0)
	fit.scale = fit.scale / Stage.FIT_SHARE * 0.97
	fit.feet = Vector2(area.get_center().x, area.end.y - Stage.MARGIN - Stage.POOL_DEPTH * fit.scale)
	var slot: Control = bag.fit_tiles[Bag.FIT_SLOTS.find("weapon")]
	var slot_rect := Rect2(slot.global_position, slot.size)
	print("Worn slot ", slot_rect, " all slots ", bag.fit_tiles.map(func(c): return c.global_position))
	await _capture("tui", panel, bag.rig, fit, {}, func(): pass, area, slot_rect)

	menu.open_from_dock("shop")
	await _frame()
	var shop: Control = menu.shop
	shop.set_process(false)
	panel = shop.preview
	area = Rect2(Vector2.ZERO, panel.size)
	fit = Stage.layout(area)
	var back := func(): Stage.disc(panel, fit, Color("#eef4e9"), Color("#c3d9c9"))
	await _capture("cua-hang", panel, shop.rig, fit, {"hide_shadow": true}, back, area)

	menu.open_from_dock("person")
	await _frame()
	menu.set_process(false)
	panel = menu.portrait
	area = Rect2(Vector2.ZERO, panel.size)
	fit = Stage.layout(area, Stage.DEFAULT_MAX_SCALE, menu.PERSON_SHARE)
	back = func(): Stage.disc(panel, fit, Bag.BAG_PARCH, Bag.BAG_SLOT_EDGE)
	await _capture("nhan-vat", panel, menu.person_rig, fit, {"hide_shadow": true}, back, area)
	lobby.queue_free()
	await _frame()

	for room in [["ghe-lon", 0, 960], ["ghe-nho", 2, 960], ["ghe-nho-640", 2, 640]]:
		root.size = Vector2i(room[2], room[2] * 9 / 16)
		var hub: Control = load("res://ui/hub.tscn").instantiate()
		hub.mode = room[1]
		root.add_child(hub)
		await _frame()
		hub.set_process(false)
		var card: Panel = hub.seat_cards[0]
		var height: float = card.size.y - hub.CARD_FOOT + hub.FIGURE_HEADROOM
		area = Rect2(-40.0, card.size.y - hub.CARD_FOOT - height, card.size.x + 80.0, height)
		fit = Stage.layout(area, hub.FIGURE_MAX_SCALE, 1.0)
		back = func(): card.draw_circle(fit.feet + Vector2(0, -2), 14.0 * fit.scale,
			Color(Bag.BAG_SLOT_EDGE, 0.25), true, -1, true)
		await _capture(room[0], card, hub.rigs[0], fit, {"angle": 37.0}, back, Rect2(Vector2.ZERO, card.size))
		hub.queue_free()
		await _frame()
	var file := FileAccess.open(out.path_join("so-do.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(metrics, "  "))
	print(metrics)
	quit()
