extends SceneTree
## Opens real pages, then redirects just the avatar and worn-slot draw signals in this process.
const Stage = preload("res://equipment/figure_stage.gd")
const Rank = preload("res://equipment/gear_rank.gd")
const Bag = preload("res://ui/equipment.gd")
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Nimbus = preload("./nimbus_nhap.gd")

const PAGES := ["tui", "nhan-vat", "cua-hang", "ghe-lon", "ghe-nho"]
const LEVELS := [5, 9, 12]
const COLORS := [Color("#0fa4ff"), Color("#0aaa2d"), Color("#d70a19")]
const NEW_REACH := 30.0
const NEW_POOL := 6.5
const TAG_GAP := 4.0

var out: String
var nimbus: Nimbus
var records: Dictionary = {}
var sample := {"time": 0.0, "tier": 0, "safe": false, "breathing": false, "new_border": false}
var scene: Control
var panel: Control
var slot: Control
var rig: RefCounted
var fit: Dictionary
var room: bool
var room_host: Control
var room_weapon: Control
var room_name: Control
var page: String


func _initialize() -> void:
	_main.call_deferred()


func _frame(count := 1) -> void:
	for i in count:
		await process_frame
	await RenderingServer.frame_post_draw


func _save(viewport: Viewport, path: String, crop := Rect2i()) -> void:
	var image := viewport.get_texture().get_image()
	if crop.has_area():
		image = image.get_region(crop)
	var error := image.save_png(out.path_join(path + ".png"))
	assert(error == OK)


func _disconnect(canvas: CanvasItem) -> void:
	for connection in canvas.draw.get_connections():
		canvas.draw.disconnect(connection.callable)


func _profile(level: int) -> Dictionary:
	var profile := Profile._starter_profile()
	var gear := Profile.loadout(profile)
	var weapon: String = gear.weapon
	var record := Profile.item_record(profile, weapon)
	assert(not record.is_empty())
	record.enhance_level = level
	record.enhance_xp = Stones.LEVEL_XP[level]
	var expected_tier := 0 if level == 0 else LEVELS.find(level) + 1
	assert(Rank.tier_of(profile, gear) == expected_tier)
	return profile


func _prepare(key: String, level: int) -> void:
	page = key
	room = key.begins_with("ghe-")
	slot = null
	room_host = null
	room_weapon = null
	room_name = null
	var profile := _profile(level)
	sample.tier = Rank.tier_of(profile, Profile.loadout(profile))
	scene = load("res://ui/hub.tscn" if room else "res://ui/lobby.tscn").instantiate()
	if room:
		scene.mode = 2 if key == "ghe-nho" else 0
	root.add_child(scene)
	await _frame(2)
	if room:
		panel = scene.seat_cards[0]
		rig = scene.rigs[0]
		room_host = panel.get_node("Host")
		room_weapon = panel.get_node("Weapon")
		room_name = panel.get_node("Name")
		var height: float = panel.size.y - scene.CARD_FOOT + scene.FIGURE_HEADROOM
		var area := Rect2(-40.0, panel.size.y - scene.CARD_FOOT - height, panel.size.x + 80.0, height)
		fit = Stage.layout(area, scene.FIGURE_MAX_SCALE, 1.0)
	else:
		var menu: Control = scene.player_menu
		var popup := {"tui": "bag", "nhan-vat": "person", "cua-hang": "shop"}[key] as String
		menu._show(popup)
		# _show reloads the normal profile before building widgets. Supply the sample in memory.
		menu._accept_profile(profile)
		match key:
			"tui":
				var bag: Control = menu.browser
				bag.show_page(profile)
				panel = bag.preview
				rig = bag.rig
				var area := Rect2(Vector2.ZERO, panel.size)
				fit = Stage.layout(area, 4.0)
				fit.scale *= 0.97 / Stage.FIT_SHARE
				fit.feet.y = area.end.y - Stage.MARGIN - Stage.POOL_DEPTH * fit.scale
				slot = bag.fit_tiles[Bag.FIT_SLOTS.find("weapon")]
				var overlay: Control = slot.get_meta("overlay")
				_disconnect(overlay)
				overlay.draw.connect(_draw_slot.bind(overlay, bag, level))
			"nhan-vat":
				menu.remove_child(menu.content)
				menu.content.queue_free()
				menu._build_person()
				panel = menu.portrait
				rig = menu.person_rig
				fit = Stage.layout(Rect2(Vector2.ZERO, panel.size), Stage.DEFAULT_MAX_SCALE, menu.PERSON_SHARE)
			"cua-hang":
				menu.shop.show_page(profile)
				panel = menu.shop.preview
				rig = menu.shop.rig
				fit = Stage.layout(Rect2(Vector2.ZERO, panel.size))
	# Let the real page finish its opening fade and seat transitions before freezing.
	await create_timer(0.42).timeout
	_disconnect(panel)
	panel.draw.connect(_draw_avatar)
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	panel.queue_redraw()
	await _frame(2)


func _safe_layout() -> Dictionary:
	if not room:
		return fit
	var h := Nimbus.HEIGHT
	# Extra 3% of D above the alpha-25 envelope for texture fringes and rotation.
	var need_above := (Nimbus.CENTRE_FROM_FEET + 0.53 * Nimbus.DIAMETER) * h
	var visible_top := room_host.position.y + room_host.size.y + TAG_GAP
	var bottom: float = room_name.position.y
	var safe_scale := minf(fit.scale, (bottom - Stage.MARGIN - visible_top) / (need_above + NEW_POOL))
	safe_scale = minf(safe_scale, (panel.size.x - 2.0 * Stage.MARGIN) / (2.0 * NEW_REACH))
	return {"scale": safe_scale, "feet": Vector2(panel.size.x * 0.5, bottom - Stage.MARGIN - NEW_POOL * safe_scale)}


func _draw_avatar() -> void:
	var active := _safe_layout() if sample.safe else fit
	var feet: Vector2 = active.feet
	var size: float = active.scale
	var options := {}
	match page:
		"nhan-vat":
			Stage.disc(panel, active, Bag.BAG_PARCH, Bag.BAG_SLOT_EDGE)
			options.hide_shadow = true
		"cua-hang":
			Stage.disc(panel, active, Color("#eef4e9"), Color("#c3d9c9"))
			options.hide_shadow = true
	if room:
		panel.draw_circle(feet + Vector2(0, -2), 14.0 * size, Color(Bag.BAG_SLOT_EDGE, 0.25), true, -1, true)
		options.angle = 37.0
	if sample.tier > 0:
		if sample.breathing:
			nimbus.draw_preview(panel, feet, size, sample.tier, sample.time, true)
		else:
			nimbus.figure_aura(panel, feet, size, sample.tier, sample.time, false)
	rig.draw(panel, feet, 1.0, options.get("angle", Stage.DEFAULT_ANGLE), size, options)


func _draw_slot(canvas: Control, bag: Control, level: int) -> void:
	if level == 0:
		return
	var tier := Rank.tier_for(level)
	if not sample.new_border:
		Rank.slot_border(canvas, tier, 4)
	else:
		var rect := Rect2(Vector2.ZERO, canvas.size)
		var color: Color = COLORS[tier - 1]
		if tier == 3:
			canvas.draw_style_box(Rank._box(Color("#ffb2aa", .22), 0, 4), rect.grow(-1))
		canvas.draw_style_box(Rank._box(Color.TRANSPARENT, 1 if tier == 1 else 2, 4, color), rect.grow(-0.5))
		if tier == 3:
			canvas.draw_style_box(Rank._box(Color.TRANSPARENT, 1, 2, Color("#ffb2aa")), rect.grow(-3.5))
	bag._draw_mark(canvas, "+%d" % level, Color("#91602b"), "bottom_left")


func _rect(control: Control, pixel: float) -> Array:
	if not is_instance_valid(control):
		return []
	var rect := control.get_global_rect()
	return [rect.position.x * pixel, rect.position.y * pixel, rect.size.x * pixel, rect.size.y * pixel]


func _metadata() -> Dictionary:
	var active := _safe_layout() if sample.safe else fit
	var pixel := float(root.size.x) / 960.0
	var feet: Vector2 = (panel.get_global_rect().position + Vector2(active.feet)) * pixel
	var size: float = active.scale * pixel
	var c := Nimbus.center(feet, size)
	return {"frame": _rect(panel, pixel), "tag": _rect(room_host, pixel), "weapon": _rect(room_weapon, pixel),
		"name": _rect(room_name, pixel), "slot": _rect(slot, pixel), "feet": [feet.x, feet.y],
		"center": [c.x,c.y], "scale": active.scale, "scale_pixels": size, "d": Nimbus.HEIGHT * Nimbus.DIAMETER * size,
		"detected_screen_scale": Nimbus.screen_scale(panel),
		"level": LEVELS[sample.tier - 1] if sample.tier > 0 else 0}


func _capture_static(root_size: int) -> void:
	for key: String in PAGES:
		for level: int in LEVELS:
			sample.breathing = false
			sample.safe = false
			sample.new_border = false
			sample.time = 0.0
			await _prepare(key, level)
			var prefix := "%s-%d-%d" % [key, root_size, level]
			records[prefix] = _metadata()
			_save(root, "man-that/" + prefix)
			if room:
				sample.safe = true
				panel.queue_redraw()
				await _frame()
				records[prefix + "-vua"] = _metadata()
				_save(root, "man-that/" + prefix + "-vua")
			if key == "tui" and root_size == 960:
				var slot_rect := slot.get_global_rect()
				var crop := Rect2i(Vector2i(slot_rect.position), Vector2i(slot_rect.size))
				_save(root, "slot-cu-%d" % level, crop)
				sample.new_border = true
				slot.get_meta("overlay").queue_redraw()
				await _frame()
				_save(root, "slot-moi-%d" % level, crop)
				if level == 12:
					sample.time = 0.0
					panel.queue_redraw()
					await _frame()
					_save(root, "tho-tat")
					sample.breathing = true
					panel.queue_redraw()
					await _frame()
					_save(root, "tho-bat")
			scene.free()
			await _frame()
		print("Captured ", key, " @ ", root_size)


func _capture_motion(key: String, level: int) -> void:
	sample.breathing = false
	sample.safe = key == "ghe-nho"
	sample.time = 0.0
	await _prepare(key, level)
	var id := "%s-%d" % [key, level]
	var metadata := _metadata()
	var frame: Array = metadata.frame
	var center: Array = metadata.center
	var left := maxi(0, roundi(center[0]) - 93)
	var top := maxi(0, mini(roundi(center[1]) - 89, roundi(frame[1])))
	var area := Rect2i(left, top, 186, 198 if key == "tui" else 218)
	var count := 270 if level == 12 else 180
	DirAccess.make_dir_recursive_absolute(out.path_join("khung-gif/" + id))
	for i in count:
		sample.time = i / 30.0
		panel.queue_redraw()
		await _frame()
		_save(root, "khung-gif/%s/%04d" % [id, i], area)
	records[id + "-gif"] = {"count": count, "fps": 30, "scope": metadata}
	scene.free()
	print("Rendered ", count, " Godot frames: ", id)
	await _frame()


func _capture_rotation() -> void:
	var view := SubViewport.new()
	view.transparent_bg = true
	view.size = Vector2i(292, 292)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var canvas := Node2D.new()
	view.add_child(canvas)
	var data := {"tier": 1, "time": 0.0, "part": 0, "front": false}
	var figure_scale := 236.0 / (Nimbus.HEIGHT * Nimbus.DIAMETER)
	var pivot := Vector2(146,146)
	var feet := pivot + Vector2(0, Nimbus.HEIGHT * Nimbus.CENTRE_FROM_FEET * figure_scale)
	canvas.draw.connect(func() -> void:
		if data.front:
			nimbus.figure_aura(canvas, feet, figure_scale, data.tier, data.time, true)
		else:
			nimbus.draw_preview(canvas, feet, figure_scale, data.tier, data.time, false, data.part))
	for tier: int in [1, 2, 3]:
		for part: int in ([0, 1] if tier == 3 else [0]):
			for t: int in [0, 1]:
				data.merge({"tier": tier, "part": part, "time": float(t)}, true)
				canvas.queue_redraw()
				await _frame()
				_save(view, "kiem-quay/%d-%d-%d" % [tier, part, t])
	data.front = true
	canvas.queue_redraw()
	await _frame()
	assert(view.get_texture().get_image().get_used_rect().size == Vector2i.ZERO)
	view.free()


func _main() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	nimbus = Nimbus.new(out.path_join("texture"))
	for path: String in ["man-that", "kiem-quay", "khung-gif"]:
		DirAccess.make_dir_recursive_absolute(out.path_join(path))
	if "--motion-only" not in args:
		for width: int in [960, 640]:
			root.size = Vector2i(width, width * 9 / 16)
			await _frame(2)
			await _capture_static(width)
		await _capture_rotation()
	else:
		records = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("so-do-man.json")))
	root.size = Vector2i(960, 540)
	await _frame(2)
	if "--static-only" not in args:
		for key: String in ["tui", "ghe-nho"]:
			for level: int in LEVELS:
				await _capture_motion(key, level)
	var file := FileAccess.open(out.path_join("so-do-man.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(records, "  "))
	file.close()
	quit()
