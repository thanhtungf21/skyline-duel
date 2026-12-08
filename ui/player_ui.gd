extends RefCounted

const UI = preload("res://ui/duel_ui.gd")
const Catalog = preload("res://equipment/catalog.gd")
const SERIF = preload("res://art/fonts/NotoSerif-Bold.ttf")

const INK := Color("#203935")
const MUTED := Color("#47635d")
const PAPER := Color("#faf4e6")
const CARD := Color("#fff9ee")
const SAND := Color("#efe7d3")
const EDGE := Color("#d3c4a8")
const PINE := Color("#183c37")
const TEAL := Color("#28766a")
const MINT := Color("#dceee2")
const GOLD := Color("#ffd586")
const WHITE := Color("#eff8ed")
const PURPLE := Color("#604583")
## Plaque colours of the derived stats (bag Character tab, lobby Person card), dark enough for
## white 13 px text (≥ 4.5:1).
const STAT_TINTS := {"damage": Color("#a5531f"), "armor": Color("#2f6fa3"), "max_hp": Color("#a83a3a"),
	"stamina": Color("#357a3f"), "crit": PURPLE}

const ICONS := {
	"home": [[[-8, 0], [0, -7], [8, 0]], [[-6, -1], [-6, 7], [6, 7], [6, -1]], [[0, 7], [0, 3]]],
	"person": [[[-8, 7], [-6, 3], [-3, 1], [3, 1], [6, 3], [8, 7]]],
	"bag": [[[-7, -3], [7, -3], [7, 7], [-7, 7], [-7, -3]], [[-4, -3], [-3, -7], [3, -7], [4, -3]], [[-3, 2], [3, 2]]],
	"shop": [[[-8, -2], [-6, -7], [6, -7], [8, -2], [-8, -2]], [[-6, -2], [-6, 7], [6, 7], [6, -2]], [[0, 2], [0, 7]]],
	"forge": [[[-6, 7], [3, -2]], [[-5, -3], [0, -8], [7, -2], [3, 2], [-5, -3]]],
	"settings": [[[-8, -4], [8, -4]], [[-8, 1], [8, 1]], [[-8, 6], [8, 6]], [[-3, -6], [-3, -2]], [[4, -1], [4, 3]], [[-2, 4], [-2, 8]]],
}


static func panel(parent: Control, bounds: Rect2, fill := PAPER, edge := EDGE, radius := 10) -> Panel:
	var block := UI.panel(parent, bounds, fill)
	block.add_theme_stylebox_override("panel", UI.panel_style(fill, edge, radius))
	return block


static func label(parent: Control, bounds: Rect2, value := "", points := 14, color := INK) -> Label:
	var node := UI.label(parent, bounds, value, points, color)
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.size = bounds.size
	return node


static func heading(parent: Control, bounds: Rect2, value: String, points := 26) -> Label:
	var node := label(parent, bounds, value, points, PINE)
	node.add_theme_font_override("font", SERIF)
	return node


static func button(parent: Control, bounds: Rect2, value: String, fill := SAND, ink := INK, edge := EDGE) -> Button:
	var node := UI.button(parent, bounds, value)
	node.add_theme_font_size_override("font_size", 14)
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for state in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		node.add_theme_color_override(state, ink)
	node.add_theme_color_override("font_disabled_color", MUTED)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var background := fill
		match state:
			"hover":
				background = fill.lightened(0.10)
			"pressed", "hover_pressed":
				background = fill.darkened(0.08)
			"disabled":
				background = SAND
		node.add_theme_stylebox_override(state, UI.panel_style(background, edge, 8))
	var focus := UI.panel_style(Color.TRANSPARENT, Color("#d09c37") if ink == WHITE else TEAL, 8)
	focus.set_border_width_all(2)
	node.add_theme_stylebox_override("focus", focus)
	node.size = bounds.size
	return node


static func search_field(parent: Control, bounds: Rect2, hint: String) -> LineEdit:
	var field := LineEdit.new()
	field.position = bounds.position
	field.size = bounds.size
	field.placeholder_text = hint
	field.set("accessibility_name", hint)
	field.add_theme_font_size_override("font_size", 14)
	field.add_theme_color_override("font_color", INK)
	field.add_theme_color_override("font_placeholder_color", MUTED)
	field.add_theme_color_override("caret_color", INK)
	var style := UI.panel_style(CARD, EDGE, 7)
	style.content_margin_left = 9
	style.content_margin_right = 9
	field.add_theme_stylebox_override("normal", style)
	var focus := UI.panel_style(Color.TRANSPARENT, TEAL, 7)
	focus.set_border_width_all(2)
	field.add_theme_stylebox_override("focus", focus)
	field.clear_button_enabled = true
	parent.add_child(field)
	return field


static func item_image(parent: Control, bounds: Rect2) -> TextureRect:
	var node := TextureRect.new()
	node.position = bounds.position
	node.size = bounds.size
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node


static func show_item(node: TextureRect, definition: Dictionary) -> void:
	var art: String = definition.get("appearance_id", "")
	node.texture = Catalog.icon(art) if not art.is_empty() else null
	node.modulate = Catalog.icon_tint(art) if not art.is_empty() else Color.WHITE


static func stone(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	var outline := PackedVector2Array()
	for point: Vector2 in [Vector2(-0.82, 0.2), Vector2(-0.57, -0.43), Vector2(0.57, -1.0),
			Vector2(0.81, 0.0), Vector2(0.45, 0.63), Vector2(-0.5, 0.98)]:
		outline.append(center + point * radius)
	canvas.draw_colored_polygon(outline, color.darkened(0.25))
	var joint := center + Vector2(0.0, -radius * 0.06)
	for face in [[0, 1, 2, 0.55], [2, 3, 4, 0.15], [4, 5, 0, -0.39]]:
		var tint := color.lightened(face[3]) if face[3] > 0.0 else color.darkened(-face[3])
		canvas.draw_colored_polygon(PackedVector2Array([joint, outline[face[0]], outline[face[1]], outline[face[2]]]), tint)
	outline.append(outline[0])
	canvas.draw_polyline(outline, Color("#263d46"), maxf(1.0, radius * 0.06), true)
	var bevel := maxf(1.0, radius * 0.05)
	canvas.draw_line(outline[2], joint, color.lightened(0.80), bevel, true)
	canvas.draw_line(joint, outline[5], color.lightened(0.50), bevel * 0.58, true)
	canvas.draw_colored_polygon(PackedVector2Array([outline[1] * 0.80 + joint * 0.20,
		outline[2] * 0.83 + outline[1] * 0.17, joint + Vector2(-radius * 0.20, -radius * 0.19)]),
		Color(color.lightened(0.92), 0.67))
	canvas.draw_polyline(PackedVector2Array([outline[0] + Vector2(0, -bevel),
		outline[5], outline[4] + Vector2(0, -bevel)]), Color("#b78951"), bevel, true)


## Approved forge material icons (SD-11 gate B), one 192×192 PNG per stack id. A missing file falls back
## to the code drawing below.
const MATERIAL_ICON_DIR := "res://art/items/stones"
## Capture scripts set this to a captures/ folder to preview icons before they are copied into art/.
static var material_preview_dir := "":
	set(value):
		material_preview_dir = value
		_material_icons.clear()
		_material_centres.clear()
static var _material_icons := {}
## Centre of each icon's visible pixels, as a fraction of the picture, offset from the middle. Stones
## sit centred already; a closed box shares its open twin's base line and so sits low without this.
static var _material_centres := {}


static func material_icon(id: String) -> Texture2D:
	if _material_icons.has(id):
		return _material_icons[id]
	var texture: Texture2D = null
	if not material_preview_dir.is_empty():
		var file := "%s/%s.png" % [material_preview_dir, id]
		if FileAccess.file_exists(file):
			var image := Image.load_from_file(file)
			image.generate_mipmaps()
			texture = ImageTexture.create_from_image(image)
	else:
		var path := "%s/%s.png" % [MATERIAL_ICON_DIR, id]
		if ResourceLoader.exists(path):
			texture = load(path)
	_material_icons[id] = texture
	_material_centres.erase(id)
	return texture


static func _material_centre(id: String, texture: Texture2D) -> Vector2:
	if not _material_centres.has(id):
		var image := texture.get_image()
		var used := image.get_used_rect() if image else Rect2i()
		_material_centres[id] = Vector2.ZERO if used.size == Vector2i.ZERO else \
			(Vector2(used.get_center()) - Vector2(image.get_size()) * 0.5) / Vector2(image.get_size())
	return _material_centres[id]


## Lid pop when a box or chest opens (SD-17, SD-18): the closed picture squashes down for
## LID_ANTICIPATE seconds, then the open picture springs up taller and settles by LID_POP.
const LID_ANTICIPATE := 0.12
const LID_POP := 0.37


## Scale of the picture `elapsed` seconds into the lid pop; ONE outside it.
static func lid_scale(elapsed: float) -> Vector2:
	if elapsed < 0.0 or elapsed >= LID_POP:
		return Vector2.ONE
	if elapsed < LID_ANTICIPATE:
		var k := elapsed / LID_ANTICIPATE
		return Vector2.ONE.lerp(Vector2(1.08, 0.88), k * k)
	# Ease-out back from the stretch, so the open box overshoots once and settles.
	var u := (elapsed - LID_ANTICIPATE) / (LID_POP - LID_ANTICIPATE) - 1.0
	var settle := 1.0 + 2.70158 * u * u * u + 1.70158 * u * u
	return Vector2(0.94, 1.1).lerp(Vector2.ONE, settle)


## Whether the open picture shows: during the squash the box is still closed.
static func lid_open(opened: bool, elapsed: float) -> bool:
	return opened and not (elapsed >= 0.0 and elapsed < LID_ANTICIPATE)


## Approved box or chest picture on its stage. The closed and open pictures share one square and one
## base line, so they swap without a jump. `height` is the visible height of the open picture, which
## fills 180 of the square's 192 px. `squash` scales the picture about its base line.
static func box_sprite(canvas: CanvasItem, id: String, center: Vector2, height: float, opened: bool, dim := false,
		squash := Vector2.ONE) -> bool:
	var texture := material_icon(id + "_open" if opened else id)
	if not texture:
		return false
	var side := height * 192.0 / 180.0
	var base := center.y + (186.0 / 192.0 - 0.5) * side
	var size := Vector2.ONE * side * squash
	var rect := Rect2(Vector2(center.x - size.x * 0.5, base - 186.0 / 192.0 * size.y), size)
	canvas.draw_texture_rect(texture, rect, false, Color(1, 1, 1, 0.4) if dim else Color.WHITE)
	return true


## Forge material icon: the approved picture when there is one, else a charm or a stone drawn in code.
## `radius` keeps the code drawing's scale; the picture fills a square of 2.4 × radius.
static func material(canvas: CanvasItem, center: Vector2, radius: float, id: String, color: Color, dim := false) -> void:
	var texture := material_icon(id)
	if texture:
		var side := Vector2.ONE * radius * 2.4
		var middle := center - _material_centre(id, texture) * side
		canvas.draw_texture_rect(texture, Rect2(middle - side * 0.5, side), false,
			Color(1, 1, 1, 0.4) if dim else Color.WHITE)
		return
	if id.begins_with("charm_"):
		charm(canvas, center, radius, id, dim)
	elif id == "box_lucky":
		box_mark(canvas, center, radius, color, dim)
	else:
		stone(canvas, center, radius, color.lerp(PAPER, 0.6) if dim else color)


## Fallback for the lucky box when its picture (art/items/stones/box_lucky.png) is missing: a red plate
## with a question mark.
static func box_mark(canvas: CanvasItem, center: Vector2, radius: float, color: Color, dim := false) -> void:
	var fill := color.lerp(PAPER, 0.5) if dim else color
	var plate := Rect2(center - Vector2(radius * 0.85, radius * 0.75), Vector2(radius * 1.7, radius * 1.5))
	canvas.draw_style_box(UI.panel_style(fill, Color("#e0913a"), maxi(3, roundi(radius * 0.16))), plate)
	var points := maxi(10, roundi(radius * 0.95))
	canvas.draw_string(SERIF, Vector2(plate.position.x, center.y + points * 0.36), "?",
		HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, points, Color("#fff4dc"))


## Forge charm after gunny-online craft-material-5/6: a golden four-point star (luck) or a blue shield
## (protection) standing on a small wooden stand, so a charm never reads as a stone.
static func charm(canvas: CanvasItem, center: Vector2, radius: float, id: String, dim := false) -> void:
	var fade := func(tone: Color) -> Color: return tone.lerp(PAPER, 0.6) if dim else tone
	var line: Color = fade.call(Color("#263d46"))
	var width := maxf(1.0, radius * 0.07)
	var r := radius
	var top := PackedVector2Array([center + Vector2(-0.72, 0.5) * r, center + Vector2(0.72, 0.5) * r,
		center + Vector2(0.9, 0.66) * r, center + Vector2(-0.9, 0.66) * r])
	var front := PackedVector2Array([center + Vector2(-0.9, 0.66) * r, center + Vector2(0.9, 0.66) * r,
		center + Vector2(0.9, 0.9) * r, center + Vector2(-0.9, 0.9) * r])
	canvas.draw_colored_polygon(front, fade.call(Color("#a8743f")))
	canvas.draw_colored_polygon(top, fade.call(Color("#e2b478")))
	var stand := PackedVector2Array([top[0], top[1], top[2], front[2], front[3], top[3], top[0]])
	canvas.draw_polyline(stand, line, width, true)
	canvas.draw_line(top[3], top[2], fade.call(Color("#835631")), width * 0.6, true)
	var body := center + Vector2(0, -0.2) * r
	if id != "charm_protect":
		# Luck charms share the star; the tier shows in its colour (15% red, 25% gold, 50% violet).
		var tone: Color = {"charm_lucky_15": Color("#d9473a"), "charm_lucky_50": Color("#8a5cd6")}.get(id, Color("#d9a42c"))
		var tips := PackedVector2Array()
		for index in 8:
			var reach := 0.8 if index % 2 == 0 else 0.32
			tips.append(body + Vector2.from_angle(-PI / 2 + index * PI / 4) * reach * r)
		canvas.draw_colored_polygon(tips, fade.call(tone))
		for lit in [[7, 0, 1], [5, 6, 7]]:
			canvas.draw_colored_polygon(PackedVector2Array([body, tips[lit[0]], tips[lit[1]], tips[lit[2]]]),
				fade.call(tone.lightened(0.45)))
		tips.append(tips[0])
		canvas.draw_polyline(tips, line, width, true)
		canvas.draw_line(body, tips[0], fade.call(Color("#fff6d6")), width * 0.8, true)
	else:
		var shape := PackedVector2Array()
		for point: Vector2 in [Vector2(0, -0.66), Vector2(0.5, -0.52), Vector2(0.5, -0.05), Vector2(0.34, 0.24),
				Vector2(0, 0.46), Vector2(-0.34, 0.24), Vector2(-0.5, -0.05), Vector2(-0.5, -0.52)]:
			shape.append(body + point * r)
		canvas.draw_colored_polygon(shape, fade.call(Color("#3f6fae")))
		canvas.draw_colored_polygon(PackedVector2Array([shape[0], shape[4], shape[5], shape[6], shape[7]]),
			fade.call(Color("#6fa0dc")))
		var rim := PackedVector2Array(shape)
		rim.append(shape[0])
		canvas.draw_polyline(rim, line, width, true)
		canvas.draw_line(shape[0], shape[4], fade.call(Color("#dcebfb")), width * 0.8, true)
		canvas.draw_line(body + Vector2(-0.24, -0.18) * r, body + Vector2(0.24, -0.18) * r,
			fade.call(Color("#dcebfb")), width * 0.8, true)


static func quest_letter(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	var size := Vector2(1.8, 1.12) * radius
	var box := Rect2(center - size * 0.5, size)
	canvas.draw_style_box(UI.panel_style(Color("#efce95"), Color("#835631"), roundi(radius * 0.15)), box)
	canvas.draw_polyline(PackedVector2Array([box.position, center, Vector2(box.end.x, box.position.y)]),
		Color("#9e6a36"), maxf(1.0, radius * 0.06), true)
	canvas.draw_circle(center, radius * 0.18, Color("#a84d53"), true, -1, true)


static func coin(canvas: CanvasItem, center: Vector2, currency: String, radius := 9.0) -> void:
	var fill: Color = {"gold": Color("#ffd182"), "premium": Color("#c7e8f0"), "bound": Color("#e8d7fb")}[currency]
	var border: Color = {"gold": Color("#955d23"), "premium": Color("#2e6777"), "bound": PURPLE}[currency]
	canvas.draw_circle(center, radius, fill, true, -1, true)
	canvas.draw_arc(center, radius - 1.0, 0, TAU, 24, border, 1, true)
	var mark: String = {"gold": "V", "premium": "X", "bound": "K"}[currency]
	var points := maxi(9, roundi(radius * 1.05))
	var typeface := ThemeDB.fallback_font
	var width := typeface.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	canvas.draw_string(typeface, center + Vector2(-width * 0.5, points * 0.35), mark,
		HORIZONTAL_ALIGNMENT_LEFT, -1, points, border)


static func icon(canvas: CanvasItem, name: String, center: Vector2, tint := WHITE) -> void:
	for path in ICONS[name]:
		var points := PackedVector2Array()
		for pair in path:
			points.append(center + Vector2(pair[0], pair[1]))
		canvas.draw_polyline(points, tint, 1.6, true)
	if name == "person":
		canvas.draw_arc(center + Vector2(0, -4.5), 3.2, 0, TAU, 20, tint, 1.5, true)


static func shard(canvas: CanvasItem, center: Vector2) -> void:
	var points := PackedVector2Array()
	for offset in [Vector2(0, -16), Vector2(14, -6), Vector2(9, 13), Vector2(-7, 16), Vector2(-14, 0)]:
		points.append(center + offset)
	canvas.draw_colored_polygon(points, Color("#90d9e4"))
	points.append(points[0])
	canvas.draw_polyline(points, Color("#246d7d"), 2, true)
	canvas.draw_line(center + Vector2(0, -15), center + Vector2(-4, 9), Color("#edfbfb"), 2, true)


static func stage(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	canvas.draw_circle(center, radius, Color("#eef4e9"), true, -1, true)
	canvas.draw_arc(center, radius + 5, 0, TAU, 64, Color("#c3d9c9"), 1.25, true)
