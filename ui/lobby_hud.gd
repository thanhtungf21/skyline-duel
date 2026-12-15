extends RefCounted
## Island-lobby HUD kit (SD-02, gate B round 2): outlined comic labels, round badges, dock tiles,
## the "Sắp có" hint card and the small drawn glyphs. Shared by the lobby map and the player menu.

const FONT = preload("res://art/fonts/baloo_extrabold.tres")
## Painted dock icons, keyed by the glyph name the dock passes. Nhân vật to Xưởng approved 2026-12-09,
## Nhiệm vụ and Bạn bè 2026-12-15 (SD-02 gates A and B).
const DOCK_ICONS := {
	"person": preload("res://art/ui/dock/dock_person.png"),
	"bag": preload("res://art/ui/dock/dock_bag.png"),
	"shop": preload("res://art/ui/dock/dock_shop.png"),
	"anvil": preload("res://art/ui/dock/dock_forge.png"),
	"scroll": preload("res://art/ui/dock/dock_quest.png"),
	"friends": preload("res://art/ui/dock/dock_friends.png"),
}
## Painted right-column icons (SD-02 gate B approved 2026-12-15): bare like the dock, no disc.
const SIDE_ICONS := {
	"gift": preload("res://art/ui/side/side_event.png"),
	"trophy": preload("res://art/ui/side/side_ranking.png"),
}

const INK := Color("#3b2414")
const CREAM := Color("#fff4db")
const MUTED := Color("#f4ecd9")
const GOLD := Color("#ffd75e")
const BRASS := Color("#dca85c")
const SHADOW := Color(0, 0, 0, 0.32)
const GLASS := Color(0.08, 0.13, 0.2, 0.62)
const SKIN := Color("#ffd9b0")


## Text in cream with a warm-brown outline and a soft drop shadow, no plate behind it.
static func outlined(parent: Control, bounds: Rect2, value: String, points: int, fill := CREAM,
		outline := 8) -> Label:
	var node := Label.new()
	node.position = bounds.position
	node.size = bounds.size
	node.text = value
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font", FONT)
	node.add_theme_font_size_override("font_size", points)
	node.add_theme_color_override("font_color", fill)
	node.add_theme_color_override("font_outline_color", INK)
	node.add_theme_constant_override("outline_size", outline)
	node.add_theme_color_override("font_shadow_color", SHADOW)
	node.add_theme_constant_override("shadow_offset_x", 0)
	node.add_theme_constant_override("shadow_offset_y", 2)
	node.add_theme_constant_override("shadow_outline_size", outline + 1)
	parent.add_child(node)
	return node


static func text_width(value: String, points: int) -> float:
	return ceilf(FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x)


static func style(fill: Color, edge: Color, radius: int, border := 2, shadow := false) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(border)
	box.set_corner_radius_all(radius)
	box.anti_aliasing = true
	if shadow:
		box.shadow_color = Color(0, 0, 0, 0.30)
		box.shadow_size = 3
		box.shadow_offset = Vector2(0, 2)
	return box


## A button with no theme boxes of its own; the owner draws every state, focus included.
static func bare_button(parent: Control, bounds: Rect2, name: String) -> Button:
	var node := Button.new()
	node.position = bounds.position
	node.size = bounds.size
	node.flat = true
	node.set("accessibility_name", name)
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		node.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	parent.add_child(node)
	return node


static func is_hot(node: Control) -> bool:
	return node.has_focus() or (node is BaseButton and node.is_hovered())


## Bare painted icon with its caption under it (right column). Locked: the owner greys the whole
## button with the shader and a corner lock sits on the art.
static func side_button(parent: Control, center: Vector2, glyph_name: String, caption: String,
		locked: bool) -> Button:
	var node := bare_button(parent, Rect2(center - Vector2(28, 24), Vector2(56, 64)), caption)
	var label := outlined(node, Rect2(-10, 43, 76, 22), caption, 16, MUTED, 7)
	node.draw.connect(func() -> void:
		var hot := is_hot(node)
		var at := Vector2(28, 24 - (3 if hot else 0))
		node.draw_set_transform(Vector2(28, 42), 0, Vector2(1, 0.32))
		node.draw_circle(Vector2.ZERO, 17.0, Color(0, 0, 0, 0.22), true, -1, true)
		node.draw_set_transform(Vector2.ZERO)
		if hot:
			node.draw_circle(at, 23.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.28), true, -1, true)
		var size := 42.0 if hot else 40.0
		node.draw_texture_rect(SIDE_ICONS[glyph_name], Rect2(at - Vector2(size, size) / 2.0, Vector2(size, size)), false)
		if node.has_focus():
			focus_ring(node, at, 24.0)
		if locked:
			lock_badge(node, at + Vector2(16, -15), 8.5)
		label.add_theme_color_override("font_color", GOLD if hot else MUTED))
	_redraw_on_state(node)
	return node


## Bare painted dock icon with its caption overlapping the foot (bottom-right dock).
## No tile or disc: the art carries its own dark outline, like the reference lobby. A locked tile has a
## corner lock and a muted caption. Not-built features are greyed by the owner's shader at full opacity
## (SD-02 gate B 2026-12-15); a tile locked only for a while (room searching) has no shader and fades.
static func dock_tile(parent: Control, origin: Vector2, glyph_name: String, caption: String) -> Button:
	var node := bare_button(parent, Rect2(origin - Vector2(12, 0), Vector2(70, 62)), caption)
	var label := outlined(node, Rect2(-4, 42, 78, 22), caption, 16, CREAM, 7)
	node.draw.connect(func() -> void:
		var hot := is_hot(node) or node.button_pressed
		var center := Vector2(35, 21 - (3 if hot else 0))
		node.draw_circle(Vector2(35, 41), 14.0, Color(0, 0, 0, 0.18), true, -1, true)
		if hot:
			node.draw_circle(center, 25.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.28), true, -1, true)
		var size := 48.0 if hot else 46.0
		var tint := Color(1, 1, 1, 0.42) if node.disabled and node.material == null else Color.WHITE
		node.draw_texture_rect(DOCK_ICONS[glyph_name], Rect2(center - Vector2(size, size) / 2.0, Vector2(size, size)), false, tint)
		if node.has_focus():
			focus_ring(node, center, 27.0)
		if node.disabled:
			lock_badge(node, center + Vector2(17, -14), 9.0)
		label.add_theme_color_override("font_color", MUTED.darkened(0.35) if node.disabled else (GOLD if hot else CREAM)))
	_redraw_on_state(node)
	node.toggled.connect(func(_on: bool) -> void: node.queue_redraw())
	return node


## Keyboard focus around a bare icon; drawn under the lock so the lock stays whole.
static func focus_ring(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	canvas.draw_arc(center, radius, 0.0, TAU, 40, INK, 4.0, true)
	canvas.draw_arc(center, radius, 0.0, TAU, 40, GOLD, 2.0, true)


static func _redraw_on_state(node: Button) -> void:
	for signal_name in ["mouse_entered", "mouse_exited", "focus_entered", "focus_exited"]:
		node.connect(signal_name, node.queue_redraw)


## Small cream card for "<mode> · Vào" and "Sắp có · <mode>".
static func hint_card(parent: Control) -> Panel:
	var card := Panel.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_stylebox_override("panel", style(CREAM, INK, 8, 2, true))
	var text := Label.new()
	text.name = "Text"
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_font_override("font", FONT)
	text.add_theme_font_size_override("font_size", 14)
	text.add_theme_color_override("font_color", INK)
	card.add_child(text)
	parent.add_child(card)
	card.hide()
	return card


static func hint_width(value: String) -> float:
	return text_width(value, 14) + 18


# ---------- glyphs: drawn in a local ±12 px box, then scaled ----------

static func shape(canvas: CanvasItem, points: Array, fill: Color, width := 1.6) -> void:
	var poly := PackedVector2Array(points)
	canvas.draw_colored_polygon(poly, fill)
	poly.append(poly[0])
	canvas.draw_polyline(poly, INK, width, true)


static func disc(canvas: CanvasItem, center: Vector2, radius: float, fill: Color, width := 1.6) -> void:
	canvas.draw_circle(center, radius, fill, true, -1, true)
	canvas.draw_arc(center, radius, 0, TAU, 32, INK, width, true)


static func lock_badge(canvas: CanvasItem, center: Vector2, radius := 8.0) -> void:
	disc(canvas, center, radius, Color("#5b4a3c"), 1.6)
	glyph(canvas, "lock", center + Vector2(0, -0.5), radius / 10.0)


static func glyph(canvas: CanvasItem, name: String, center: Vector2, scale := 1.0) -> void:
	canvas.draw_set_transform(center, 0, Vector2.ONE * scale)
	match name:
		"person":
			shape(canvas, [Vector2(-9, 10), Vector2(-7, 3), Vector2(-3, 1), Vector2(3, 1), Vector2(7, 3), Vector2(9, 10)], CREAM)
			disc(canvas, Vector2(0, -4), 5.2, SKIN)
		"gear":
			var points := []
			for k in 8:
				var a := k * TAU / 8.0
				for pair in [[7.4, -0.39], [10.6, -0.2], [10.6, 0.2], [7.4, 0.39]]:
					points.append(Vector2.from_angle(a + pair[1]) * pair[0])
			shape(canvas, points, Color("#dfe6ec"))
			disc(canvas, Vector2.ZERO, 3.4, Color("#5f6f7d"), 1.4)
		"swords":
			for side in [-1.0, 1.0]:
				var tip := Vector2(-10 * side, -10)
				var hilt := Vector2(7 * side, 7)
				var guard := Vector2(3 * side, 3)
				canvas.draw_line(tip, hilt, INK, 5.2, true)
				canvas.draw_line(tip, hilt, Color("#e8eef2"), 3.0, true)
				canvas.draw_line(hilt - Vector2(guard.y, -guard.x) - guard * 0.2, hilt + Vector2(guard.y, -guard.x) - guard * 0.2, INK, 4.6, true)
				canvas.draw_line(hilt - Vector2(guard.y, -guard.x) - guard * 0.2, hilt + Vector2(guard.y, -guard.x) - guard * 0.2, GOLD, 2.6, true)
				disc(canvas, hilt + guard, 2, Color("#c98a4b"), 1.2)
		"lock":
			canvas.draw_arc(Vector2(0, -2), 3.6, PI, TAU, 14, INK, 4.2, true)
			canvas.draw_arc(Vector2(0, -2), 3.6, PI, TAU, 14, CREAM, 2.0, true)
			shape(canvas, [Vector2(-5.5, -2), Vector2(5.5, -2), Vector2(5.5, 6), Vector2(-5.5, 6)], CREAM, 1.4)
			canvas.draw_circle(Vector2(0, 1.5), 1.3, INK, true, -1, true)
	canvas.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
