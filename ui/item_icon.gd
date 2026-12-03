extends Control
## Compact symbols for the combat toolbar and the active buffs.

const Rules = preload("res://battle/match_rules.gd")
const GUARD := -1

## Per item: glow/base colour, then the shape drawn on top.
const COLORS := {
	Rules.Item.PLUS_ONE: Color("#ffd166"),
	Rules.Item.PLUS_TWO: Color("#ff9f43"),
	Rules.Item.TRIPLE: Color("#7bdff2"),
	Rules.Item.FREEZE: Color("#9fe3ff"),
	Rules.Item.TELEPORT: Color("#c3f584"),
	Rules.Item.DAMAGE_30: Color("#ffa997"),
	Rules.Item.DAMAGE_50: Color("#ffc1b5"),
	GUARD: Color("#d0c0ff"),
}

var item := 0
var dimmed := false
var charges := -1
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


func set_charge_count(count: int) -> void:
	if charges != count:
		charges = count
		queue_redraw()


func _draw() -> void:
	var fade := 0.58 if dimmed else 1.0
	var base: Color = COLORS[item]
	var tint := Color(base.lightened(0.15), fade)
	var center := Vector2(edge, edge) * 0.5
	match item:
		Rules.Item.PLUS_ONE, Rules.Item.PLUS_TWO:
			_centered_text("+1" if item == Rules.Item.PLUS_ONE else "+2", center + Vector2(0, 5), 16, tint)
		Rules.Item.TRIPLE:
			for direction in range(-1, 2):
				var tip := center + Vector2(direction * 6, -10)
				draw_line(center, tip, tint, 1.6, true)
				draw_circle(tip, 1.6, tint, true, -1, true)
			_centered_text("×3", center + Vector2(0, 12), 11, tint)
		Rules.Item.FREEZE:
			for direction in range(3):
				var arm := Vector2.from_angle(PI * direction / 3.0) * 8.5
				draw_line(center - arm, center + arm, tint, 1.5, true)
		Rules.Item.TELEPORT:
			draw_colored_polygon(PackedVector2Array([center + Vector2(-8, 1), center + Vector2(9, -8),
				center + Vector2(4, 8), center + Vector2(0, 2)]), tint)
		Rules.Item.DAMAGE_30, Rules.Item.DAMAGE_50:
			_centered_text("30%" if item == Rules.Item.DAMAGE_30 else "50%", center + Vector2(0, 4), 13, tint)
		GUARD:
			draw_colored_polygon(PackedVector2Array([center + Vector2(-8, -7), center + Vector2(0, -10),
				center + Vector2(8, -7), center + Vector2(7, 3), center + Vector2(0, 9), center + Vector2(-7, 3)]), tint)
	if charges >= 0:
		_centered_text(str(charges), Vector2(edge - 4, edge - 2), 10, tint)


func _centered_text(value: String, baseline: Vector2, font_size: int, tint: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at := baseline - Vector2(width * 0.5, 0)
	draw_string_outline(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 2, Color("#1b2433", tint.a))
	draw_string(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, tint)
