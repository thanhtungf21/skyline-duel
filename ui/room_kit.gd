extends RefCounted
## Code-drawn polish for the waiting room: option 1 of docs/design/ui-style-gap.md. Thicker dark
## edges, buttons with a lip under them, outlined Baloo text and short motions (150–300 ms, scale and
## opacity only). Colours come from the bag theme (`BAG_*`). When the painted UI kit of
## docs/design/ui-kit-brief.md is approved, `box` and `tone` are the two places to swap for textures.

const Bag = preload("res://ui/equipment.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")
const SERIF = preload("res://art/fonts/NotoSerif-Bold.ttf")

const OUTLINE := Color("#3b1d0b")
const LIP := Color("#2b170a")
const TEAMS := [Color("#2f8a86"), Color("#d9702a")]
const WHITE := Color("#fffaf0")

## Button tones: fill, edge, lip under the button, text colour, text outline (transparent = none).
const TONES := {
	"gold": [Bag.BAG_GOLD, Bag.BAG_GOLD_EDGE, Color("#7a4f0e"), Bag.BAG_INK, Color.TRANSPARENT],
	"green": [Color("#3d9e52"), Color("#1c5e2c"), Color("#134a22"), WHITE, Color("#134a22")],
	"red": [Color("#dc4f36"), Color("#7e1c10"), Color("#5a140b"), WHITE, Color("#5a140b")],
	"cream": [Bag.BAG_CREAM, Bag.BAG_PARCH_EDGE, Color("#8a6034"), Bag.BAG_INK, Color.TRANSPARENT],
	"dim": [Color("#cdb48a"), Color("#a88a5c"), Color("#8a6c43"), Color("#6f532f"), Color.TRANSPARENT],
	"chip": [Bag.BAG_CHIP, Color("#4a2610"), LIP, Bag.BAG_CREAM, Color.TRANSPARENT],
	"slot": [Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE, Color("#b9976a"), Bag.BAG_INK, Color.TRANSPARENT],
}
const PRESS_SCALE := 0.96


## A flat box with a dark edge and an optional solid lip below it (the concept's `0 4px 0` shadow).
static func box(fill: Color, edge: Color, radius := 10, width := 2, lip := Color.TRANSPARENT, lip_px := 0) -> StyleBoxFlat:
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


static func panel(parent: Control, bounds: Rect2, fill: Color, edge: Color, radius := 10, width := 2) -> Panel:
	var node := Panel.new()
	node.position = bounds.position
	node.size = bounds.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_stylebox_override("panel", box(fill, edge, radius, width))
	parent.add_child(node)
	return node


## The wood window: gold trim inside a dark outline, a lip under it and the dark title strip.
static func window(parent: Control, bounds: Rect2) -> Panel:
	var node := panel(parent, bounds, Bag.BAG_WOOD, Bag.BAG_TRIM, 14, 3)
	node.add_theme_stylebox_override("panel", box(Bag.BAG_WOOD, Bag.BAG_TRIM, 14, 3, LIP, 6))
	node.mouse_filter = Control.MOUSE_FILTER_STOP
	node.draw.connect(func() -> void:
		var outer := box(Color.TRANSPARENT, LIP, 16, 2)
		outer.draw_center = false
		node.draw_style_box(outer, Rect2(-2, -2, node.size.x + 4, node.size.y + 4))
		node.draw_style_box(box(Bag.BAG_TITLE_BAR, LIP, 9, 1), Rect2(5, 5, node.size.x - 10, 46))
	)
	return node


## Parchment pane with its serif heading in the title colour.
static func pane(parent: Control, bounds: Rect2) -> Panel:
	return panel(parent, bounds, Bag.BAG_PARCH, Bag.BAG_PARCH_EDGE, 10, 2)


static func text(parent: Control, bounds: Rect2, value: String, points := 14, color := Bag.BAG_INK) -> Label:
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


static func heading(parent: Control, bounds: Rect2, value: String, points := 16, color := Bag.BAG_TITLE) -> Label:
	var node := text(parent, bounds, value, points, color)
	node.add_theme_font_override("font", SERIF)
	return node


## Cream or gold text with a dark-brown outline, as on the lobby labels.
static func outlined(parent: Control, bounds: Rect2, value: String, points: int, fill := WHITE, outline := 6,
		edge := OUTLINE) -> Label:
	var node := text(parent, bounds, value, points, fill)
	outline_text(node, edge, outline)
	return node


static func outline_text(node: Control, edge: Color, outline: int) -> void:
	node.add_theme_color_override("font_outline_color", edge)
	node.add_theme_constant_override("outline_size", outline)


static func button(parent: Control, bounds: Rect2, value: String, tone := "cream", points := 15) -> Button:
	var node := Button.new()
	node.position = bounds.position
	node.size = bounds.size
	node.text = value
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.add_theme_font_override("font", FONT)
	node.add_theme_font_size_override("font_size", points)
	var focus := box(Color.TRANSPARENT, Bag.BAG_ORANGE, 10, 3)
	focus.draw_center = false
	focus.expand_margin_left = 3
	focus.expand_margin_right = 3
	focus.expand_margin_top = 3
	focus.expand_margin_bottom = 3
	node.add_theme_stylebox_override("focus", focus)
	set_tone(node, tone)
	press_motion(node)
	parent.add_child(node)
	return node


## Restyle a button. `keep_when_disabled` keeps the tone's colours when the button is disabled (a countdown that
## cannot be pressed still reads green); otherwise a disabled button turns dim.
static func set_tone(node: Button, tone: String, keep_when_disabled := false) -> void:
	var colors: Array = TONES[tone]
	var lip_px := 4 if node.size.y >= 40 else 3
	var radius := 12 if node.size.y >= 40 else 8
	var width := 3 if node.size.y >= 40 else 2
	node.add_theme_stylebox_override("normal", box(colors[0], colors[1], radius, width, colors[2], lip_px))
	node.add_theme_stylebox_override("hover", box(colors[0].lightened(0.1), colors[1], radius, width, colors[2], lip_px))
	var pressed := box(colors[0].darkened(0.08), colors[1], radius, width, colors[2], 1)
	pressed.content_margin_top = 2
	node.add_theme_stylebox_override("pressed", pressed)
	node.add_theme_stylebox_override("hover_pressed", pressed)
	var dim: Array = colors if keep_when_disabled else TONES.dim
	node.add_theme_stylebox_override("disabled", box(dim[0], dim[1], radius, width, dim[2], lip_px))
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		node.add_theme_color_override(state, colors[3])
	node.add_theme_color_override("font_disabled_color", dim[3])
	var edge: Color = dim[4] if node.disabled else colors[4]
	node.add_theme_color_override("font_outline_color", edge)
	node.add_theme_constant_override("outline_size", 0 if edge.a == 0.0 else 5)
	node.set_meta("tone", tone)


## Pressing shrinks the button to 0.96 around its centre and lets go in 120 ms.
static func press_motion(node: Button) -> void:
	node.resized.connect(func() -> void: node.pivot_offset = node.size * 0.5)
	node.pivot_offset = node.size * 0.5
	node.button_down.connect(func() -> void: _scale_to(node, PRESS_SCALE, 0.08))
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


## A stamp or number lands: from `start` scale and transparent to full size, with a small overshoot.
static func pop(node: Control, start := 1.3, seconds := 0.22) -> void:
	node.pivot_offset = node.size * 0.5
	if not node.is_inside_tree():
		return
	var old: Tween = node.get_meta("pop_tween") if node.has_meta("pop_tween") else null
	if old != null and old.is_valid():
		old.kill()
	node.scale = Vector2.ONE * start
	node.modulate.a = 0.0
	var tween := node.create_tween().set_parallel()
	tween.tween_property(node, "scale", Vector2.ONE, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "modulate:a", 1.0, seconds * 0.6)
	node.set_meta("pop_tween", tween)


## Something arrives from `offset` away and fades in (seat joins, the VS fighters).
static func slide_in(node: Control, offset: Vector2, seconds := 0.24) -> void:
	if not node.is_inside_tree():
		return
	var home: Vector2 = node.get_meta("home", node.position)
	node.set_meta("home", home)
	var old: Tween = node.get_meta("slide_tween") if node.has_meta("slide_tween") else null
	if old != null and old.is_valid():
		old.kill()
	node.position = home + offset
	node.modulate.a = 0.0
	var tween := node.create_tween().set_parallel()
	tween.tween_property(node, "position", home, seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "modulate:a", 1.0, seconds * 0.7)
	node.set_meta("slide_tween", tween)


## The shine on the top part of a glossy button.
static func gloss(node: Button) -> void:
	if node.button_pressed or node.disabled:
		return
	var shine := box(Color(1, 1, 1, 0.28), Color.TRANSPARENT, 9, 0)
	shine.corner_radius_bottom_left = 3
	shine.corner_radius_bottom_right = 3
	node.draw_style_box(shine, Rect2(4, 3, node.size.x - 8, node.size.y * 0.4))
