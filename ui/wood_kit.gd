extends RefCounted
## Concept look shared by Cửa hàng, Túi and Xưởng (docs/plan/sd-16-shop.md#giao-diện-theo-concept-2026-12-10):
## a tan wood window with plank seams, a striped awning carrying the outlined title, khaki fields with a
## stitched seam, dark icon wells, glossy gold and red tabs, teal filter chips and glossy buttons.
## Everything is drawn in code. When the painted UI kit of docs/design/ui-kit-brief.md passes its two
## gates, `draw_frame`, `draw_awning`, `field_style` and `TONES` are the places to swap for textures.
## Self-contained on purpose: ui/equipment.gd preloads it, and ui/room_kit.gd preloads ui/equipment.gd.

const FONT = preload("res://art/fonts/baloo_extrabold.tres")

const OUTLINE := Color("#3b220f")
const WOOD := Color("#8a6236")
const WOOD_SEAM := Color("#6f4b26")
const WOOD_LIGHT := Color("#a57a47")
const FIELD := Color("#a8874f")
const FIELD_EDGE := Color("#5e4220")
const STITCH := Color("#d8bd84")
const CARD := Color("#7a5a32")
const CARD_EDGE := Color("#4f3719")
const CARD_HOVER := Color("#8c6a3d")
const WELL := Color("#3f2712")
const WELL_EDGE := Color("#1f1307")
const PAPER := Color("#f6eedb")
const PAPER_EDGE := Color("#b89a66")
const SLOT := Color("#e6dcc4")
const SLOT_EDGE := Color("#a88d5e")
const BAR := Color("#e2c48a")
const INK := Color("#3d240d")
const MUTED := Color("#6a4d2a")
const LIGHT := Color("#fff7e4")
const LIGHT_MUTED := Color("#f0dcb2")
const PRICE := Color("#ffe08a")
const HOT := Color("#d6301f")
const OWNED := Color("#2f7a3e")
const AWNING_TEAL := [Color("#1f8f8a"), Color("#e3aaa4")]
const AWNING_WOOD := [Color("#6b3f1c"), Color("#d98b3c")]

## Button tones: fill, edge, lip, text colour, text outline (transparent = none).
const TONES := {
	"gold": [Color("#f2c62c"), Color("#9a6a0a"), Color("#6a4706"), Color("#4a2405"), Color.TRANSPARENT],
	"red": [Color("#e4521d"), Color("#8a2208"), Color("#5c1604"), LIGHT, Color("#6a1a05")],
	"green": [Color("#4aa83c"), Color("#22621a"), Color("#16430f"), LIGHT, Color("#1a4d12")],
	"teal": [Color("#2e9f94"), Color("#12645c"), Color("#0b443e"), LIGHT, Color("#0d4a44")],
	"teal_on": [Color("#52cbbb"), Color("#fff2c8"), Color("#0b443e"), LIGHT, Color("#0d4a44")],
	"steel": [Color("#6f7477"), Color("#2c3033"), Color("#1c1f21"), LIGHT, Color("#25292b")],
	"cream": [Color("#f6e7c4"), Color("#9c7a45"), Color("#6e522a"), INK, Color.TRANSPARENT],
	"dim": [Color("#9c8a6c"), Color("#6c5c42"), Color("#4c402d"), Color("#e4d6ba"), Color.TRANSPARENT],
	# Dark wood for tabs not chosen (Túi tab row and storage tabs, SD-15 Pha F).
	"bark": [Color("#7d4a22"), Color("#3f220c"), Color("#2b1606"), Color("#f3ddb0"), Color.TRANSPARENT],
}


# --- Boxes ----------------------------------------------------------------------------------------

## A box with a dark edge and an optional solid lip under it.
static func box(fill: Color, edge: Color, radius := 8, width := 2, lip := Color.TRANSPARENT, lip_px := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	if lip_px > 0:
		style.shadow_color = lip
		style.shadow_size = 1
		style.shadow_offset = Vector2(0, lip_px)
	return style


## Baloo text, optionally outlined: the concept's white titles with a dark-brown edge.
static func text(parent: Control, bounds: Rect2, value: String, points := 14, color := INK) -> Label:
	var node := Label.new()
	node.position = bounds.position
	node.size = bounds.size
	node.text = value
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.add_theme_font_override("font", FONT)
	node.add_theme_font_size_override("font_size", points)
	node.add_theme_color_override("font_color", color)
	parent.add_child(node)
	return node


static func outlined(parent: Control, bounds: Rect2, value: String, points: int, fill := LIGHT, outline := 6,
		edge := OUTLINE) -> Label:
	var node := text(parent, bounds, value, points, fill)
	outline_text(node, edge, outline)
	return node


static func outline_text(node: Control, edge: Color, outline: int) -> void:
	node.add_theme_color_override("font_outline_color", edge)
	node.add_theme_constant_override("outline_size", outline)


## Pressing shrinks a button to 0.96 around its centre and lets go in 120 ms.
static func press_motion(node: Button) -> void:
	node.resized.connect(func() -> void: node.pivot_offset = node.size * 0.5)
	node.pivot_offset = node.size * 0.5
	node.button_down.connect(func() -> void: _scale_to(node, 0.96, 0.08))
	node.button_up.connect(func() -> void: _scale_to(node, 1.0, 0.12))


static func _scale_to(node: Control, value: float, seconds: float) -> void:
	if not node.is_inside_tree():
		node.scale = Vector2.ONE * value
		return
	var old: Tween = node.get_meta("scale_tween") if node.has_meta("scale_tween") else null
	if old != null and old.is_valid():
		old.kill()
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector2.ONE * value, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	node.set_meta("scale_tween", tween)


## The shine on the top part of a glossy button.
static func gloss(node: Button) -> void:
	if node.button_pressed or node.disabled or node.get_meta("tone", "") == "cream":
		return
	var shine := box(Color(1, 1, 1, 0.28), Color.TRANSPARENT, 7, 0)
	shine.corner_radius_bottom_left = 3
	shine.corner_radius_bottom_right = 3
	node.draw_style_box(shine, Rect2(4, 3, node.size.x - 8, node.size.y * 0.4))


## A khaki field sunk into the wood: dark rim, a darker top edge as the inner shadow.
static func field_style(fill := FIELD) -> StyleBoxFlat:
	var style := box(fill, FIELD_EDGE, 8, 2)
	style.border_width_top = 3
	return style


static func panel(parent: Control, bounds: Rect2, style: StyleBox) -> Panel:
	var node := Panel.new()
	node.position = bounds.position
	node.size = bounds.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_stylebox_override("panel", style)
	parent.add_child(node)
	return node


## The wood window behind a screen. Its content sits on fields placed over it.
static func window(parent: Control, bounds: Rect2) -> Panel:
	var node := panel(parent, bounds, StyleBoxEmpty.new())
	node.mouse_filter = Control.MOUSE_FILTER_STOP
	node.draw.connect(func() -> void: draw_frame(node, Rect2(Vector2.ZERO, node.size)))
	return node


## A field with a stitched seam just inside its rim, like the concept's sewn leather panels.
static func field(parent: Control, bounds: Rect2, fill := FIELD, stitched := true) -> Panel:
	var node := panel(parent, bounds, field_style(fill))
	if stitched:
		node.draw.connect(func() -> void:
			draw_stitch(node, Rect2(Vector2(5, 6), node.size - Vector2(10, 11)), Color(STITCH, 0.75)))
	return node


## Cream page for the figure and item text (the concept's fitting-room field).
static func paper(parent: Control, bounds: Rect2) -> Panel:
	var style := box(PAPER, PAPER_EDGE, 8, 2)
	style.border_width_top = 3
	return panel(parent, bounds, style)


static func draw_frame(canvas: CanvasItem, rect: Rect2, radius := 14) -> void:
	canvas.draw_style_box(box(OUTLINE, OUTLINE, radius + 2, 0, Color(0, 0, 0, 0.35), 5), rect.grow(2))
	canvas.draw_style_box(box(WOOD, WOOD_LIGHT, radius, 2), rect)
	# Plank seams with short lighter grain strokes; fixed positions so the frame never shimmers.
	var seam := 26.0
	var y := rect.position.y + seam
	var row := 0
	while y < rect.end.y - 8:
		canvas.draw_line(Vector2(rect.position.x + 4, y), Vector2(rect.end.x - 4, y), WOOD_SEAM, 2.0)
		canvas.draw_line(Vector2(rect.position.x + 4, y + 2), Vector2(rect.end.x - 4, y + 2), Color(WOOD_LIGHT, 0.45), 1.0)
		for index in range(3):
			var x := rect.position.x + fposmod(row * 157.0 + index * 263.0, maxf(rect.size.x - 90, 1)) + 20
			canvas.draw_line(Vector2(x, y - seam * 0.5), Vector2(x + 46, y - seam * 0.5), Color(WOOD_SEAM, 0.55), 1.0)
		y += seam
		row += 1
	# Brass rivets in the corners.
	for corner in [Vector2(10, 10), Vector2(rect.size.x - 10, 10), Vector2(10, rect.size.y - 10), rect.size - Vector2(10, 10)]:
		var at: Vector2 = rect.position + corner
		canvas.draw_circle(at, 4.0, OUTLINE)
		canvas.draw_circle(at, 3.0, Color("#e2b04a"))
		canvas.draw_circle(at - Vector2(1, 1), 1.2, Color("#fff0b8"))


static func draw_stitch(canvas: CanvasItem, rect: Rect2, color: Color, dash := 5.0, gap := 4.0) -> void:
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for index in range(4):
		var from: Vector2 = corners[index]
		var to: Vector2 = corners[(index + 1) % 4]
		var length := from.distance_to(to)
		var step := (to - from) / maxf(length, 1.0)
		var walked := 4.0
		while walked < length - 4.0:
			canvas.draw_line(from + step * walked, from + step * minf(walked + dash, length - 4.0), color, 1.0)
			walked += dash + gap


## The striped awning across the top of a window, title on it in outlined white.
static func awning(parent: Control, bounds: Rect2, title: String, colors: Array, points := 26) -> Control:
	var node := Control.new()
	node.position = bounds.position
	node.size = bounds.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.draw.connect(func() -> void: draw_awning(node, Rect2(Vector2.ZERO, node.size), colors))
	parent.add_child(node)
	if not title.is_empty():
		var label := outlined(node, Rect2(14, 0, bounds.size.x - 28, bounds.size.y - 9), title, points, LIGHT, 7, OUTLINE)
		label.name = "Title"
	return node


static func draw_awning(canvas: CanvasItem, rect: Rect2, colors: Array) -> void:
	var base: Color = colors[0]
	var stripe: Color = colors[1]
	var body := Rect2(rect.position, Vector2(rect.size.x, rect.size.y - 9))
	canvas.draw_style_box(box(OUTLINE, OUTLINE, 10, 0, Color(0, 0, 0, 0.3), 4), body.grow(2))
	canvas.draw_style_box(box(base, base.darkened(0.35), 9, 1), body)
	var width := 13.0
	var x := body.position.x + 8.0
	var index := 0
	while x < body.end.x - 4.0:
		var right := minf(x + width, body.end.x - 4.0)
		if index % 2 == 1:
			canvas.draw_rect(Rect2(x, body.position.y + 6, right - x, body.size.y - 6), stripe)
		# Scallops hang under the awning in the stripe's colour.
		var middle := Vector2((x + right) * 0.5, body.end.y)
		var flap: Color = stripe if index % 2 == 1 else base
		canvas.draw_circle(middle, (right - x) * 0.5 + 0.5, OUTLINE)
		canvas.draw_circle(middle, (right - x) * 0.5 - 1.0, flap)
		x += width
		index += 1
	# Top band and a soft shine.
	canvas.draw_style_box(box(base.darkened(0.25), Color.TRANSPARENT, 9, 0), Rect2(body.position, Vector2(body.size.x, 7)))
	canvas.draw_rect(Rect2(body.position.x + 6, body.position.y + 8, body.size.x - 12, 3), Color(1, 1, 1, 0.18))


## A small tab label standing on a field's top edge ("Mua nhiều", "Giỏ hàng").
static func tab_label(parent: Control, bounds: Rect2, title: String, fill := FIELD) -> Label:
	var tab := panel(parent, bounds, StyleBoxEmpty.new())
	tab.draw.connect(func() -> void:
		var style := box(fill, FIELD_EDGE, 8, 2)
		style.corner_radius_bottom_left = 0
		style.corner_radius_bottom_right = 0
		style.border_width_bottom = 0
		tab.draw_style_box(style, Rect2(Vector2.ZERO, tab.size + Vector2(0, 3))))
	return outlined(tab, Rect2(Vector2(8, 0), bounds.size - Vector2(16, 0)), title, 15, LIGHT, 5, OUTLINE)


## Dark square behind an icon so the art pops, with a thin light inner rim.
static func draw_well(canvas: CanvasItem, rect: Rect2) -> void:
	canvas.draw_style_box(box(WELL, WELL_EDGE, 6, 2), rect)
	canvas.draw_style_box(box(Color.TRANSPARENT, Color(1, 1, 1, 0.12), 5, 1), rect.grow(-2))


## The red "Hot" or "-20%" ribbon pinned over the top-left of an icon.
static func draw_ribbon(canvas: CanvasItem, at: Vector2, text: String, fill := HOT) -> void:
	var font := FONT
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14
	var tail := PackedVector2Array([at + Vector2(4, 18), at + Vector2(12, 18), at + Vector2(4, 24)])
	canvas.draw_colored_polygon(tail, fill.darkened(0.45))
	canvas.draw_style_box(box(fill, fill.darkened(0.4), 4, 1), Rect2(at, Vector2(width, 19)))
	canvas.draw_rect(Rect2(at + Vector2(2, 2), Vector2(width - 4, 5)), Color(1, 1, 1, 0.22))
	canvas.draw_string_outline(font, at + Vector2(7, 14), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, fill.darkened(0.5))
	canvas.draw_string(font, at + Vector2(7, 14), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, LIGHT)


## A filled triangle pointing left or right, doubled with a bar for first/last page buttons.
static func draw_arrow(canvas: CanvasItem, center: Vector2, direction: int, end := false, color := OUTLINE) -> void:
	var tip := Vector2(5.5 * direction, 0)
	var shift := Vector2(-3.0 * direction, 0) if end else Vector2.ZERO
	canvas.draw_colored_polygon(PackedVector2Array([center + shift + tip, center + shift - tip + Vector2(0, -6),
		center + shift - tip + Vector2(0, 6)]), color)
	if end:
		canvas.draw_rect(Rect2(center + Vector2(6.0 * direction - 1.5, -6), Vector2(3, 12)), color)


# --- Buttons --------------------------------------------------------------------------------------

## Glossy button with a lip, the shine on its top part and the press-to-0.96 motion.
static func button(parent: Control, bounds: Rect2, title: String, tone := "gold", points := 15) -> Button:
	var node := Button.new()
	node.position = bounds.position
	node.size = bounds.size
	node.text = title
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.add_theme_font_override("font", FONT)
	node.add_theme_font_size_override("font_size", points)
	var focus := box(Color.TRANSPARENT, Color("#fff2a8"), 9, 2)
	focus.draw_center = false
	focus.set_expand_margin_all(2)
	node.add_theme_stylebox_override("focus", focus)
	set_tone(node, tone)
	press_motion(node)
	node.draw.connect(gloss.bind(node))
	parent.add_child(node)
	return node


## A two-state button: `idle` tone, and `on` tone while pressed (tabs and filter chips).
static func toggle(parent: Control, bounds: Rect2, title: String, idle := "gold", on := "red", points := 15) -> Button:
	var node := button(parent, bounds, title, idle, points)
	node.toggle_mode = true
	set_tone(node, idle, on)
	return node


static func set_tone(node: Button, tone: String, on := "") -> void:
	var colors: Array = TONES[tone]
	var lip_px := 4 if node.size.y >= 36 else 3
	var radius := 10 if node.size.y >= 36 else 7
	var width := 2
	node.add_theme_stylebox_override("normal", box(colors[0], colors[1], radius, width, colors[2], lip_px))
	node.add_theme_stylebox_override("hover", box(colors[0].lightened(0.12), colors[1], radius, width, colors[2], lip_px))
	var lit: Array = TONES[on] if not on.is_empty() else colors
	var pressed := box(lit[0] if not on.is_empty() else lit[0].darkened(0.08), lit[1], radius, width, lit[2], 1 if on.is_empty() else lip_px)
	if on.is_empty():
		pressed.content_margin_top = 2
	node.add_theme_stylebox_override("pressed", pressed)
	node.add_theme_stylebox_override("hover_pressed", pressed)
	var dim: Array = TONES.dim
	node.add_theme_stylebox_override("disabled", box(dim[0], dim[1], radius, width, dim[2], lip_px))
	for state in ["font_color", "font_hover_color", "font_focus_color"]:
		node.add_theme_color_override(state, colors[3])
	for state in ["font_pressed_color", "font_hover_pressed_color"]:
		node.add_theme_color_override(state, lit[3])
	node.add_theme_color_override("font_disabled_color", dim[3])
	node.set_meta("tone", tone)
	node.set_meta("tone_on", on)
	_sync_outline(node)
	# Godot keeps one text outline for every state: show the lit tone's only while pressed (white on
	# red), so dark text on gold or cream stays crisp. Synced on draw because set_pressed_no_signal
	# emits nothing.
	if not on.is_empty() and not node.has_meta("outline_sync"):
		node.set_meta("outline_sync", true)
		node.draw.connect(_sync_outline.bind(node))
	if on == "teal_on" and not node.has_meta("lit_ring"):
		node.set_meta("lit_ring", true)
		node.draw.connect(draw_lit_ring.bind(node))


## The chosen teal chip wears a cream ring inside a dark one, so it stands out on khaki and on paper alike.
static func draw_lit_ring(node: Button) -> void:
	if not node.button_pressed or node.disabled:
		return
	var radius := 10 if node.size.y >= 36 else 7
	var lip := 3.0
	var inner := box(Color.TRANSPARENT, LIGHT, radius + 2, 2)
	inner.draw_center = false
	node.draw_style_box(inner, Rect2(-2, -2, node.size.x + 4, node.size.y + lip + 4))
	var outer := box(Color.TRANSPARENT, OUTLINE, radius + 4, 2)
	outer.draw_center = false
	node.draw_style_box(outer, Rect2(-4, -4, node.size.x + 8, node.size.y + lip + 8))


static func _sync_outline(node: Button) -> void:
	var on: String = node.get_meta("tone_on", "")
	var key: String = on if node.button_pressed and not on.is_empty() else node.get_meta("tone")
	var edge: Color = TONES[key][4]
	var width := 0 if edge.a == 0.0 else 4
	if node.get_theme_constant("outline_size") != width or node.get_theme_color("font_outline_color") != edge:
		node.add_theme_color_override("font_outline_color", edge)
		node.add_theme_constant_override("outline_size", width)
		# A theme change inside draw does not repaint this frame; ask for one more.
		node.queue_redraw.call_deferred()
