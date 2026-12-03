extends Control
## Square glowing icon for an in-match support item (SD-12 styling option A). Drawn from shapes, not copied art.
## Shape and a short badge carry the meaning, so colour alone never tells items apart.

const Rules = preload("res://battle/match_rules.gd")
const RIM := Color("#1b2433")

## Per item: glow/base colour, then the shape drawn on top.
const COLORS := {
	Rules.Item.PLUS_ONE: Color("#ffd166"),
	Rules.Item.PLUS_TWO: Color("#ff9f43"),
	Rules.Item.TRIPLE: Color("#7bdff2"),
	Rules.Item.FREEZE: Color("#9fe3ff"),
	Rules.Item.TELEPORT: Color("#c3f584"),
	Rules.Item.DAMAGE_30: Color("#ff7a59"),
	Rules.Item.DAMAGE_50: Color("#ff4d6d"),
}

var item := 0
var dimmed := false
## Edge length in pixels. Drawing uses this, not `size`, because a Control clamps `size` to its minimum size.
var edge := 30.0


func _init(item_id := 0, pixels := 30.0) -> void:
	item = item_id
	edge = pixels
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(pixels, pixels)
	size = Vector2(pixels, pixels)


func set_dimmed(value: bool) -> void:
	if dimmed != value:
		dimmed = value
		queue_redraw()


func _draw() -> void:
	var base: Color = COLORS.get(item, Color.WHITE)
	var fade := 0.4 if dimmed else 1.0
	var box := Rect2(Vector2.ZERO, Vector2(edge, edge))
	# Glow ring, dark tile, bright rim.
	draw_rect(box.grow(-0.5), Color(base, 0.22 * fade))
	draw_rect(box.grow(-2), Color(RIM, 0.95))
	draw_rect(box.grow(-2), Color(base, fade), false, 2.0)
	var c := Vector2(edge, edge) * 0.5
	var scale := edge / 30.0
	var ink := Color(base.lightened(0.35), fade)
	var font := ThemeDB.fallback_font
	match item:
		Rules.Item.PLUS_ONE, Rules.Item.PLUS_TWO:
			var count := 1 if item == Rules.Item.PLUS_ONE else 2
			for index in count:
				var x := c.x - 5.0 * (count - 1) + index * 10.0
				_shell(Vector2(x, c.y + 1), 4.0, ink)
			_badge("+%d" % count, font, base, fade)
		Rules.Item.TRIPLE:
			for angle in [-0.5, 0.0, 0.5]:
				var tip := Vector2(c.x + sin(angle) * 11.0, c.y - cos(angle) * 11.0 + 3.0)
				draw_line(Vector2(c.x, c.y + 8.0), tip, ink, 2.0, true)
				draw_circle(tip, 2.0, ink)
			_badge("x3", font, base, fade)
		Rules.Item.FREEZE:
			for angle in 3:
				var turn := PI * angle / 3.0
				var arm := Vector2(cos(turn), sin(turn)) * 9.0
				draw_line(c - arm, c + arm, ink, 2.0, true)
			draw_circle(c, 2.0, Color.WHITE * Color(1, 1, 1, fade))
		Rules.Item.TELEPORT:
			var wing := PackedVector2Array([Vector2(c.x - 9, c.y + 4), Vector2(c.x - 3, c.y - 8), Vector2(c.x + 1, c.y - 1),
				Vector2(c.x + 9, c.y - 6), Vector2(c.x + 4, c.y + 8), Vector2(c.x - 1, c.y + 2)])
			draw_colored_polygon(wing, ink)
		Rules.Item.DAMAGE_30, Rules.Item.DAMAGE_50:
			var arrow := PackedVector2Array([Vector2(0, -10), Vector2(8, 0), Vector2(3, 0), Vector2(3, 8), Vector2(-3, 8),
				Vector2(-3, 0), Vector2(-8, 0)])
			for index in arrow.size():
				arrow[index] = c + arrow[index] * scale
			draw_colored_polygon(arrow, ink)
			_badge("%d%%" % (30 if item == Rules.Item.DAMAGE_30 else 50), font, base, fade)


func _shell(at: Vector2, radius: float, color: Color) -> void:
	draw_circle(at, radius, color)
	draw_rect(Rect2(at + Vector2(-radius, -radius * 3.0), Vector2(radius * 2.0, radius * 2.4)), color)


func _badge(text: String, font: Font, color: Color, fade: float) -> void:
	# A compact icon (in a 28 px button) leaves the label to the button text instead.
	if edge < 28.0:
		return
	var at := Vector2(edge - 3.0, edge - 3.0)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	var pos := at - Vector2(width, 0)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color(RIM, fade))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(color.lightened(0.5), fade))
