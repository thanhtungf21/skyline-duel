extends SceneTree
## Fixtures live in this process. Invoke with an absolute R2 directory and a fresh XDG_DATA_HOME.
const Catalog = preload("res://equipment/catalog.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const Profile = preload("res://equipment/profile.gd")
const HeadLayers = preload("res://equipment/head_layers.gd")
const StyleB = preload("res://equipment/style_b_art.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const Hub = preload("res://ui/hub.gd")
const LOBBY = preload("res://ui/lobby.tscn")
const ROOM = preload("res://ui/hub.tscn")
const SHIRT := "shirt_pilot"
const HAT := "hat_aviator"
const GLASSES := "glasses_round"
const FRAMES := {"nam": "male", "nu": "female"}
const TITLES := {"hair_short": "Tóc Ngắn", "hair_bob": "Tóc Nâu cúp",
	HAT: "Mũ Phi công", GLASSES: "Kính Tròn"}
const FRONT := {"hair_short": "toc-truoc", "hair_bob": "toc-truoc", HAT: "non-truoc", GLASSES: "kinh"}
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var output: String
var origins: Dictionary
var scales := {}


class Sheet extends Control:
	var title: String
	var caption: String
	var tiles: Array[Dictionary] = []
	var columns: int
	var rows: int

	func _draw() -> void:
		var u := size.x / 960.0
		draw_rect(Rect2(Vector2.ZERO, size), Color("#efe4d4"))
		_label(Vector2(24, 35) * u, title, roundi(22 * u), size.x - 48 * u)
		_label(Vector2(24, 62) * u, caption, roundi(15 * u), size.x - 48 * u)
		var gap := 10 * u
		var start := Vector2(24, 80) * u
		var cell := (size - start - Vector2(24, 24) * u
			- gap * Vector2(columns - 1, rows - 1)) / Vector2(columns, rows)
		for index in tiles.size():
			var tile: Dictionary = tiles[index]
			var pos := start + Vector2(index % columns, floori(float(index) / columns)) * (cell + Vector2.ONE * gap)
			var box := Rect2(pos, cell)
			draw_rect(box, Color("#fff9ef"))
			draw_rect(box, Color("#c9b398"), false, u)
			_label(pos + Vector2(4, 20) * u, tile.label, roundi(15 * u), cell.x - 8 * u)
			if tile.has("detail"):
				_label(pos + Vector2(4, 38) * u, tile.detail, roundi(14 * u), cell.x - 8 * u)
			var feet := pos + Vector2(cell.x / 2.0, cell.y - 20 * u)
			draw_ellipse_floor(feet, u)
			var scale: float = tile.scale * u
			draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE * scale, 0.0, feet - Nv1.SOLE * scale))
			for layer: Dictionary in tile.layers:
				draw_texture(layer.texture, layer.origin, layer.get("tint", Color.WHITE))
			draw_set_transform_matrix(Transform2D.IDENTITY)

	func draw_ellipse_floor(feet: Vector2, u: float) -> void:
		draw_set_transform(feet, 0.0, Vector2(1.0, 0.25))
		draw_circle(Vector2.ZERO, 30 * u, Color("#e6d4bb"), true, -1, true)
		draw_set_transform(Vector2.ZERO)

	func _label(at: Vector2, label: String, font_size: int, width: float) -> void:
		draw_string(ThemeDB.fallback_font, at, label, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, Color("#39271e"))


func _initialize() -> void:
	_run.call_deferred()


func _save(path: String, dimensions: Vector2i) -> void:
	root.size = dimensions
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size() == dimensions)
	assert(image.save_png(output.path_join(path + ".png")) == OK)
	print("saved ", path)


func _dir(id: String) -> String:
	return output.path_join(id).path_join("ingame")


func _key(id: String, stem: String) -> String:
	return "r2/" + id + "/" + stem


func _position(xy: Array) -> Vector2:
	return Vector2(xy[0], xy[1])


func _sprite(id: String, stem: String) -> Image:
	var image := Image.load_from_file(_dir(id).path_join(stem + ".png"))
	assert(not image.is_empty())
	image.convert(Image.FORMAT_RGBA8)
	return image


func _texture(image: Image) -> ImageTexture:
	assert(image.generate_mipmaps() == OK)
	return ImageTexture.create_from_image(image)


func _install(sex: String) -> void:
	for id: String in FRONT:
		var stem: String = FRONT[id] + "-" + sex
		var key := _key(id, stem)
		var image := _sprite(id, stem)
		Nv1._textures[key] = _texture(image)
		var layer_origins: Dictionary = Nv1.LAYERS.data
		layer_origins[key] = origins[id][stem]
		Catalog._definitions[id] = Catalog.item(id).merged({"avatar_only": true, "avatar_layer": key}, true)
		if id == HAT:
			# Nv1 still routes hats without hides_slots through the Model B front bridge.
			# Invert its transform to draw this exact crop while keeping the normal head.
			var number: int = HeadLayers.ids("hat")[id]
			var ratio := Nv1.HEAD_RECT.size / StyleB.FRONT_BOUNDS.size
			var position := StyleB.FRONT_BOUNDS.position + (_position(origins[id][stem]) - Nv1.HEAD_RECT.position) / ratio
			var extent := Vector2(image.get_size()) / ratio
			HeadLayers.entry("hat", number)["front"] = {
				"texture": key, "origin": [position.x, position.y], "size": [extent.x, extent.y],
			}
			HeadLayers._textures[key] = Nv1._textures[key]


func _assert_look(rig: RefCounted, frame: String, id: String) -> void:
	var look := Stage.gear(rig)
	assert(look.frame == frame and look.shirt == SHIRT)
	assert(look[Catalog.item(id).slot_type] == id)
	var drawn := Nv1.layers(look, Catalog.avatar_items(look))
	assert(drawn.any(func(entry: Dictionary) -> bool: return entry.get("layer") == frame + "_pilot"))


func _capture(id: String, sex: String, frame: String) -> void:
	var slot: String = Catalog.item(id).slot_type
	var gear := Catalog.clothing_parts(SHIRT).merged({"frame": frame, "weapon": Catalog.DEMO_DEFAULT_WEAPON, slot: id})
	var prepare := func(profile: Dictionary) -> Error:
		for item: String in [gear.shirt, gear.pants, gear.boots, id]:
			if Profile.owned_count(profile, item) == 0:
				profile.items.append(Profile.new_item(item))
		return Profile._set_loadout(profile, gear)
	assert(Profile.update(prepare) == OK)
	assert(Profile.loadout(Profile.load_profile()).get(slot) == id)
	var lobby: Control = LOBBY.instantiate()
	root.add_child(lobby)
	await process_frame
	for page: String in ["bag", "person", "shop"]:
		lobby.player_menu.open(page)
		await process_frame
		match page:
			"bag":
				var bag: Control = lobby.player_menu.browser
				bag._set_bag_tab(bag._tab_of(Catalog.item(id)))
				_assert_look(bag.rig, frame, id)
				assert(bag.visible_ids.has(id))
				scales.bag = Stage.layout(Rect2(Vector2.ZERO, bag.preview.size), 4.0).scale / Stage.FIT_SHARE * 0.97 * Nv1.PIXEL
			"person":
				_assert_look(lobby.player_menu.person_rig, frame, id)
			"shop":
				var shop: Control = lobby.player_menu.shop
				shop._set_section("apparel")
				shop._set_query(TITLES[id])
				assert(shop.card_ids.has(id))
				shop._pick(id)
				_assert_look(shop.rig, frame, id)
		for dimensions: Vector2i in SIZES:
			await _save("%s/ingame/%s-%s-%d" % [id, page, sex, dimensions.x], dimensions)
	lobby.queue_free()
	await process_frame
	var hub: Control = ROOM.instantiate()
	hub.mode = 0
	root.add_child(hub)
	await process_frame
	_assert_look(hub.rigs[0], frame, id)
	var card_size: Vector2 = hub.seat_cards[0].size
	var height := card_size.y - Hub.CARD_FOOT + Hub.FIGURE_HEADROOM
	var box := Rect2(-40.0, card_size.y - Hub.CARD_FOOT - height, card_size.x + 80.0, height)
	scales.phong = Stage.layout(box, Hub.FIGURE_MAX_SCALE, Hub.FIGURE_SHARE).scale * Nv1.PIXEL
	for dimensions: Vector2i in SIZES:
		await _save("%s/ingame/phong-%s-%d" % [id, sex, dimensions.x], dimensions)
	hub.queue_free()
	await process_frame


func _draft(id: String, part: String, sex: String) -> Dictionary:
	var stem := part + "-" + sex
	return {"texture": _texture(_sprite(id, stem)), "origin": _position(origins[id][stem])}


func _existing(key: String, tint := Color.WHITE) -> Dictionary:
	return {"texture": Nv1.texture(key), "origin": _position(Nv1.LAYERS.data[key]), "tint": tint}


func _masked(layer: Dictionary, mask: Image, mask_origin: Vector2i) -> Dictionary:
	var image: Image = layer.texture.get_image()
	image.convert(Image.FORMAT_RGBA8)
	var offset := Vector2i(layer.origin) - mask_origin
	var bounds := Rect2i(Vector2i.ZERO, mask.get_size())
	for y in image.get_height():
		for x in image.get_width():
			var point := offset + Vector2i(x, y)
			if not bounds.has_point(point) or mask.get_pixelv(point).r < 0.5:
				image.set_pixel(x, y, Color.TRANSPARENT)
	return layer.merged({"texture": _texture(image)}, true)


func _full(sex: String, hair: String, hat: bool, glasses: bool) -> Array[Dictionary]:
	var frame: String = FRAMES[sex]
	var back := {}
	var front := _existing(frame + "_hair")
	if hair.is_empty() and sex == "nu":
		back = _existing("female_hair_back")
	elif hair == "hair_bob":
		back = _draft(hair, "toc-sau", sex)
	if not hair.is_empty():
		front = _draft(hair, "toc-truoc", sex)
	var layers: Array[Dictionary] = []
	if hat:
		layers.append(_draft(HAT, "non-sau", sex))
		var mask := _sprite(HAT, "mat-na-cat-toc-" + sex)
		var at := Vector2i(_position(origins[HAT]["mat-na-cat-toc-" + sex]))
		front = _masked(front, mask, at)
		if not back.is_empty():
			back = _masked(back, mask, at)
	if not back.is_empty():
		layers.append(back)
	for part in ["pilot", "head", "face", "whites", "iris", "brows"]:
		layers.append(_existing(frame + "_" + part, Nv1.DEFAULT_IRIS[frame] if part == "iris" else Color.WHITE))
	if glasses:
		layers.append(_draft(GLASSES, "kinh", sex))
	layers.append(front)
	if hat:
		layers.append(_draft(HAT, "non-truoc", sex))
	return layers


func _sheets() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var scales_file := FileAccess.open(output.path_join("ti-le-khung.json"), FileAccess.WRITE)
	scales_file.store_string(JSON.stringify(scales, "\t") + "\n")
	scales_file.close()
	for id: String in TITLES:
		var sheet := Sheet.new()
		sheet.title = TITLES[id] + " · Dựng lớp"
		sheet.caption = "Áo Phi công · Cỡ avatar lấy từ Túi và ghế Phòng"
		sheet.columns = 2
		sheet.rows = 2
		for sex: String in FRAMES:
			var hair := id if id.begins_with("hair_") else ""
			var layers := _full(sex, hair, id == HAT, true)
			var name := "Nam" if sex == "nam" else "Nữ"
			sheet.tiles.append({"label": name + " · Túi", "scale": scales.bag, "layers": layers})
			sheet.tiles.append({"label": name + " · Phòng", "scale": scales.phong, "layers": layers})
		await _save_sheet(sheet, id + "/ingame/dung-lop")
	var hats := Sheet.new()
	hats.title = "Mũ Phi công · Đội và tháo"
	hats.caption = "Cỡ Túi · Áo Phi công và Kính Tròn trên cả sáu phối"
	hats.columns = 6
	hats.rows = 2
	for sex: String in FRAMES:
		for hair in ["", "hair_short", "hair_bob"]:
			for on: bool in [true, false]:
				var name := "Nam" if sex == "nam" else "Nữ"
				var label: String = TITLES.get(hair, "Tóc nền")
				hats.tiles.append({"label": label, "detail": "%s · %s" % [name, "Đội" if on else "Tháo"],
					"scale": scales.bag, "layers": _full(sex, hair, on, true)})
	await _save_sheet(hats, HAT + "/ingame/doi-thao")


func _save_sheet(sheet: Sheet, path: String) -> void:
	root.add_child(sheet)
	for dimensions: Vector2i in SIZES:
		sheet.size = Vector2(dimensions)
		sheet.queue_redraw()
		var suffix := "" if dimensions.x == 960 else "-640"
		await _save(path + suffix, dimensions)
	sheet.free()


func _run() -> void:
	assert(OS.get_cmdline_user_args().size() == 1)
	output = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"))
	for id: String in TITLES:
		origins[id] = JSON.parse_string(FileAccess.get_file_as_string(_dir(id).path_join("layers.json")))
		var offers: Array = Catalog.DATA.data.offers
		if not offers.any(func(offer: Dictionary) -> bool: return offer.item_id == id):
			offers.push_front({"item_id": id, "price": 0, "section": "apparel"})
	for sex: String in FRAMES:
		_install(sex)
		for id: String in TITLES:
			await _capture(id, sex, FRAMES[sex])
	await _sheets()
	quit()
