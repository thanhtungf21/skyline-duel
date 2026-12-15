extends RefCounted
## Island-lobby HUD kit (SD-02, gate B round 2): outlined comic labels, round badges, dock tiles,
## the "Sắp có" hint card and the badge glyphs. Shared by the lobby map and the player menu.

const FONT = preload("res://art/fonts/baloo_extrabold.tres")
## Painted dock icons (SD-02, gate A approved 2026-12-09), keyed by the glyph name the dock passes.
const DOCK_ICONS := {
	"person": preload("res://art/ui/dock/dock_person.png"),
	"bag": preload("res://art/ui/dock/dock_bag.png"),
	"shop": preload("res://art/ui/dock/dock_shop.png"),
	"anvil": preload("res://art/ui/dock/dock_forge.png"),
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


## Round badge button with a caption under it (right column). Locked badges carry a corner lock.
static func round_button(parent: Control, center: Vector2, glyph_name: String, caption: String,
		color: Color, locked: bool) -> Button:
	var node := bare_button(parent, Rect2(center - Vector2(28, 24), Vector2(56, 64)), caption)
	var label := outlined(node, Rect2(-10, 43, 76, 22), caption, 16, MUTED, 7)
	node.draw.connect(func() -> void:
		var hot := is_hot(node)
		var at := Vector2(28, 24)
		node.draw_circle(at + Vector2(0, 2), 23, SHADOW, true, -1, true)
		disc(node, at, 22, GOLD if hot else BRASS, 2.2)
		disc(node, at, 18, color.lightened(0.12) if hot else color, 1.4)
		node.draw_arc(at, 14.5, PI * 1.1, PI * 1.6, 12, Color(1, 1, 1, 0.45), 2.4, true)
		glyph(node, glyph_name, at, 1.05)
		if locked:
			lock_badge(node, at + Vector2(16, -15), 8.5)
		label.add_theme_color_override("font_color", GOLD if hot else MUTED))
	_redraw_on_state(node)
	return node


## Bare painted dock icon with its caption overlapping the foot (bottom-right dock).
## No tile or disc: the art carries its own dark outline, like the reference lobby.
## A glyph without painted art (Nhiệm vụ, Bạn bè until their icons pass the gates) draws as a coloured
## disc in the same 46 px footprint.
static func dock_tile(parent: Control, origin: Vector2, glyph_name: String, caption: String, color: Color) -> Button:
	var node := bare_button(parent, Rect2(origin - Vector2(12, 0), Vector2(70, 62)), caption)
	var label := outlined(node, Rect2(-4, 42, 78, 22), caption, 16, CREAM, 7)
	node.draw.connect(func() -> void:
		var hot := is_hot(node) or node.button_pressed
		var center := Vector2(35, 21 - (3 if hot else 0))
		node.draw_circle(Vector2(35, 41), 14.0, Color(0, 0, 0, 0.18), true, -1, true)
		if hot:
			node.draw_circle(center, 25.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.28), true, -1, true)
		var size := 48.0 if hot else 46.0
		# Locked: faded art, a lock and a muted caption, so it reads without colour (SD-02 phase 6).
		var tint := Color(1, 1, 1, 0.42) if node.disabled else Color.WHITE
		if DOCK_ICONS.has(glyph_name):
			node.draw_texture_rect(DOCK_ICONS[glyph_name], Rect2(center - Vector2(size, size) / 2.0, Vector2(size, size)), false, tint)
		else:
			disc(node, center, size * 0.45, GOLD if hot else BRASS, 2.2)
			disc(node, center, size * 0.37, color.lightened(0.12) if hot else color, 1.4)
			glyph(node, glyph_name, center, 1.2)
		if node.disabled:
			lock_badge(node, center + Vector2(17, -14), 9.0)
		if node.has_focus():
			node.draw_arc(center, 27.0, 0.0, TAU, 40, INK, 4.0, true)
			node.draw_arc(center, 27.0, 0.0, TAU, 40, GOLD, 2.0, true)
		label.add_theme_color_override("font_color", MUTED.darkened(0.35) if node.disabled else (GOLD if hot else CREAM)))
	_redraw_on_state(node)
	node.toggled.connect(func(_on: bool) -> void: node.queue_redraw())
	return node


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
		"friends":
			shape(canvas, [Vector2(-1, 10), Vector2(0, 4), Vector2(4, 2), Vector2(9, 2), Vector2(12, 4), Vector2(13, 10)], Color("#d8f1d0"))
			disc(canvas, Vector2(7, -3), 4.2, SKIN)
			shape(canvas, [Vector2(-12, 10), Vector2(-10, 4), Vector2(-6, 2), Vector2(-1, 2), Vector2(2, 4), Vector2(4, 10)], CREAM)
			disc(canvas, Vector2(-4, -3), 4.6, SKIN)
		"scroll":
			shape(canvas, [Vector2(-7, -9), Vector2(8, -9), Vector2(8, 10), Vector2(-7, 10)], Color("#f6e2b2"))
			for y in [-4, 0, 4]:
				canvas.draw_line(Vector2(-4, y), Vector2(5, y), Color("#a8673a"), 1.4, true)
			disc(canvas, Vector2(-8, -9), 2.4, Color("#d9a95f"), 1.2)
			disc(canvas, Vector2(8, 10), 2.4, Color("#d9a95f"), 1.2)
		"gift":
			shape(canvas, [Vector2(-9, -2), Vector2(9, -2), Vector2(9, 10), Vector2(-9, 10)], Color("#ff6b6f"))
			shape(canvas, [Vector2(-11, -7), Vector2(11, -7), Vector2(11, -2), Vector2(-11, -2)], Color("#ff8a8d"))
			shape(canvas, [Vector2(-2, -7), Vector2(2, -7), Vector2(2, 10), Vector2(-2, 10)], GOLD, 1.2)
			disc(canvas, Vector2(-4, -10), 3, GOLD, 1.2)
			disc(canvas, Vector2(4, -10), 3, GOLD, 1.2)
		"trophy":
			canvas.draw_arc(Vector2(-8, -4), 4, PI * 0.5, PI * 1.5, 12, INK, 2.2, true)
			canvas.draw_arc(Vector2(8, -4), 4, -PI * 0.5, PI * 0.5, 12, INK, 2.2, true)
			shape(canvas, [Vector2(-8, -10), Vector2(8, -10), Vector2(6, 0), Vector2(2, 3), Vector2(2, 6), Vector2(6, 10),
				Vector2(-6, 10), Vector2(-2, 6), Vector2(-2, 3), Vector2(-6, 0)], GOLD)
			canvas.draw_line(Vector2(-4, -7), Vector2(-3, -2), Color(1, 1, 1, 0.7), 1.6, true)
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
