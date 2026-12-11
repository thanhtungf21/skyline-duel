extends Control

const PLAYER_UI = preload("res://ui/player_ui.gd")
const FONT = preload("res://art/fonts/NotoSerif-Bold.ttf")
const SIZE := Vector2(960, 540)
const FRAME := Rect2(Vector2.ZERO, SIZE)
const NAVY := Color("#122a43")
const BRASS := Color("#dca85c")
const CREAM := Color("#fff4db")
const MUTED := Color("#f2e7cd")
const UI_ZONES := [
	Rect2(0, 0, 960, 49),
	Rect2(0, 49, 288, 43),
	Rect2(864, 81, 96, 351),
	Rect2(0, 474, 960, 66),
]

var buildings: Array = []
var layers: Dictionary = {}
var face: Texture2D
var ink: Control
var hovered := ""
var tooltip := Rect2()
var card_text := ""
var profile_rect := Rect2(12, 52, 253, 36)
var top := Rect2(0, 0, 960, 46)
var footer := UI_ZONES[3]


func _ready() -> void:
	var folder: String = get_script().resource_path.get_base_dir()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("hotspots.json")))
	face = load_texture(folder.path_join("lobby_map.webp"))
	var shader := Shader.new()
	shader.code = FileAccess.get_file_as_string(folder.path_join("building_effect.gdshader"))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for building in data["buildings"]:
		var poly := PackedVector2Array()
		for point in building["polygon"]:
			poly.append(Vector2(point[0], point[1]))
		var bounds := Rect2(poly[0], Vector2.ZERO)
		for point in poly:
			bounds = bounds.expand(point)
		building["shape"] = poly
		building["bounds"] = bounds
		var anchor := Vector2(building["label_anchor"][0], building["label_anchor"][1])
		var width := text_width(building["label"], 16) + (20 if building["open"] else 36)
		building["tag"] = Rect2(anchor - Vector2(width * 0.5, 11), Vector2(width, 22))
		buildings.append(building)
		var layer := TextureRect.new()
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.texture = load_texture(folder.path_join("buildings").path_join(building["id"] + ".png"))
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.size = SIZE
		layer.visible = not building["open"]
		var effect := ShaderMaterial.new()
		effect.shader = shader
		if not building["open"]:
			effect.set_shader_parameter("saturation", data["locked_saturation"])
			effect.set_shader_parameter("darken", data["locked_darken"])
		layer.material = effect
		add_child(layer)
		layers[building["id"]] = layer
	ink = Control.new()
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ink)
	ink.draw.connect(draw_overlay)


func load_texture(path: String) -> ImageTexture:
	# captures/ is ignored by the Godot importer, so load these draft assets directly.
	var img := Image.load_from_file(path)
	assert(not img.is_empty(), path)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _draw() -> void:
	if face:
		draw_texture_rect(face, FRAME, false)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var canvas_position: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		hover_at(canvas_position)


func hover_at(point: Vector2) -> void:
	var target := ""
	for building in buildings:
		if building["tag"].has_point(point) or Geometry2D.is_point_in_polygon(point, building["shape"]):
			target = building["id"]
			break
	if target == hovered:
		return
	hovered = target
	tooltip = Rect2()
	for building in buildings:
		var active: bool = hovered == building["id"]
		var layer: TextureRect = layers[building["id"]]
		layer.visible = active or not building["open"]
		layer.material.set_shader_parameter("outline", active and building["open"])
		if active:
			card_text = ("%s · Vào" if building["open"] else "Sắp có · %s") % building["subtitle"]
			tooltip = place_tooltip(building["bounds"], text_width(card_text, 14) + 18)
	ink.queue_redraw()


func rect_polygon(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)])


func place_tooltip(bounds: Rect2, width: float) -> Rect2:
	var reserved: Array[Rect2] = []
	reserved.assign(UI_ZONES)
	reserved.append(Rect2(394, 250, 158, 80))  # Keep the fountain clear.
	for building in buildings:
		reserved.append(building["tag"].grow(3))

	var best := Rect2()
	var best_score := -INF
	for gap: int in [3, 5, 7, 9, 12, 16, 20, 22, 26, 32, 38, 44, 50, -6, -16, -26]:
		for step in range(-30, 31):
			var slide := step * 0.02
			var x: float = bounds.get_center().x + slide * bounds.size.x - width / 2.0
			var y: float = bounds.get_center().y + slide * bounds.size.y - 12
			for origin in [
				Vector2(x, bounds.position.y - 24 - gap), Vector2(x, bounds.end.y + gap),
				Vector2(bounds.position.x - width - gap, y), Vector2(bounds.end.x + gap, y),
			]:
				var card := Rect2(origin.round(), Vector2(width, 24))
				if not FRAME.grow(-4).encloses(card):
					continue
				var clearance := 24.0
				for obstacle in reserved:
					if card.grow(2).intersects(obstacle):
						clearance = -INF
						break
					clearance = minf(clearance, rect_distance(card, obstacle))
				if clearance == -INF:
					continue
				var card_border := rect_polygon(card.grow(2))
				for building in buildings:
					var obstacle: Rect2 = building["bounds"]
					if not card.grow(2).intersects(obstacle):
						continue
					if not Geometry2D.intersect_polygons(card_border, building["shape"]).is_empty():
						clearance = -INF
						break
				var score: float = clearance - absf(gap) * 0.25 - absf(slide) * 5.0
				if score > best_score:
					best = card
					best_score = score
	return best


func rect_distance(a: Rect2, b: Rect2) -> float:
	return Vector2(
		maxf(b.position.x - a.end.x, a.position.x - b.end.x),
		maxf(b.position.y - a.end.y, a.position.y - b.end.y)
	).max(Vector2.ZERO).length()


func text_width(value: String, font_size: int) -> float:
	return ceilf(FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)


func center_text(rect: Rect2, value: String, font_size: int, color: Color = Color.WHITE) -> void:
	var origin := rect.get_center() - Vector2(text_width(value, font_size) / 2.0, 0)
	origin.y += (FONT.get_ascent(font_size) - FONT.get_descent(font_size)) / 2.0
	ink.draw_string(FONT, origin, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func plate(rect: Rect2, fill: Color, stroke: Color, radius: int, shadow: bool = false) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = stroke
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	if shadow:
		box.shadow_color = Color("#10213270")
		box.shadow_size = 2
		box.shadow_offset = Vector2(0, 2)
	ink.draw_style_box(box, rect)


func draw_lock(center: Vector2) -> void:
	ink.draw_arc(center + Vector2(0, -2), 3, PI, TAU, 10, CREAM, 1.5, true)
	ink.draw_rect(Rect2(center + Vector2(-4.5, -2), Vector2(9, 7)), CREAM)
	ink.draw_circle(center + Vector2(0, 1), 1, NAVY, true, -1, true)


func draw_overlay() -> void:
	for building in buildings:
		var tag: Rect2 = building["tag"]
		var active: bool = hovered == building["id"]
		plate(tag, Color("#284b59") if active else NAVY, CREAM if active else BRASS, 5, true)
		if not building["open"]:
			draw_lock(Vector2(tag.position.x + 12, tag.get_center().y))
			tag.position.x += 15
			tag.size.x -= 15
		center_text(tag, building["label"], 16, Color.WHITE if building["open"] else MUTED)

	plate(top, NAVY, BRASS, 6)
	center_text(Rect2(15, 0, 175, 46), "Skyline Duel", 24, CREAM)
	var balances := [["gold", "Vàng  1.250"], ["premium", "Xu  30"], ["bound", "Xu khóa  100"]]
	for index in balances.size():
		var chip := Rect2(519 + 142 * index, 9, 133, 28)
		plate(chip, CREAM, BRASS, 7)
		PLAYER_UI.coin(ink, chip.position + Vector2(16, 14), balances[index][0])
		center_text(Rect2(chip.position + Vector2(22, 0), Vector2(106, 28)), balances[index][1], 14, NAVY)

	plate(profile_rect, NAVY, BRASS, 7, true)
	ink.draw_circle(Vector2(32, 70), 12, BRASS, true, -1, true)
	center_text(Rect2(20, 58, 24, 24), "P1", 12, NAVY)
	center_text(Rect2(48, 52, 118, 36), "Khách P1 · Cấp 1", 13)
	var player_button := Rect2(171, 59, 86, 22)
	plate(player_button, CREAM, BRASS, 4)
	center_text(player_button, "Nhân vật", 13, NAVY)

	for index in 2:
		var center := Vector2(918, 121 + 46 * index)
		ink.draw_circle(center, 16, BRASS, true, -1, true)
		ink.draw_circle(center, 15, NAVY, true, -1, true)
		PLAYER_UI.icon(ink, "settings" if index == 0 else "shop", center, CREAM)

	plate(footer, NAVY, BRASS, 7)
	var items := [["bag", "Túi"], ["shop", "Cửa hàng"], ["forge", "Xưởng"], ["settings", "Cài đặt"]]
	for index in items.size():
		var button := Rect2(11 + 236 * index, 485, 230, 44)
		plate(button, Color("#1b3b52"), Color("#42627a"), 6)
		var left := button.get_center().x - (text_width(items[index][1], 18) + 29) / 2.0
		PLAYER_UI.icon(ink, items[index][0], Vector2(left + 9, button.get_center().y), BRASS)
		center_text(Rect2(left + 28, button.position.y, text_width(items[index][1], 18), 44), items[index][1], 18)

	if tooltip.has_area():
		plate(tooltip, Color("#0d2033"), BRASS, 6, true)
		center_text(tooltip, card_text, 14, CREAM)
