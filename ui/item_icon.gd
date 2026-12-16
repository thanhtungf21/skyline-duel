extends Control
## Compact symbols for the combat toolbar and the active buffs.

const Rules = preload("res://battle/match_rules.gd")
const GUARD := -1

const ICONS := {
	Rules.Item.PLUS_ONE: preload("res://art/items/illustrated/extra_one.png"),
	Rules.Item.PLUS_TWO: preload("res://art/items/illustrated/extra_two.png"),
	Rules.Item.TRIPLE: preload("res://art/items/illustrated/triple.png"),
	Rules.Item.FREEZE: preload("res://art/items/illustrated/freeze.png"),
	Rules.Item.TELEPORT: preload("res://art/items/illustrated/teleport.png"),
	Rules.Item.DAMAGE_30: preload("res://art/items/illustrated/damage_30.png"),
	Rules.Item.DAMAGE_50: preload("res://art/items/illustrated/damage_50.png"),
	Rules.Item.DAMAGE_10: preload("res://art/items/illustrated/damage_10.png"),
	Rules.Item.DAMAGE_20: preload("res://art/items/illustrated/damage_20.png"),
	Rules.Item.DAMAGE_40: preload("res://art/items/illustrated/damage_40.png"),
	Rules.Item.NUCLEAR: preload("res://art/items/illustrated/nuclear.png"),
	Rules.Item.WIND: preload("res://art/items/illustrated/wind.png"),
	Rules.Item.RAGE_UP: preload("res://art/items/illustrated/rage.png"),
	GUARD: preload("res://art/items/illustrated/guard.png"),
}

## Per item: glow/base colour, then the shape drawn on top.
const COLORS := {
	Rules.Item.PLUS_ONE: Color("#ffd166"),
	Rules.Item.PLUS_TWO: Color("#ff9f43"),
	Rules.Item.TRIPLE: Color("#7bdff2"),
	Rules.Item.FREEZE: Color("#9fe3ff"),
	Rules.Item.TELEPORT: Color("#c3f584"),
	Rules.Item.DAMAGE_30: Color("#ffa997"),
	Rules.Item.DAMAGE_50: Color("#ffc1b5"),
	Rules.Item.DAMAGE_10: Color("#ffa997"),
	Rules.Item.DAMAGE_20: Color("#ffa997"),
	Rules.Item.DAMAGE_40: Color("#ffc1b5"),
	Rules.Item.NUCLEAR: Color("#ffb347"),
	Rules.Item.WIND: Color("#7fe3c4"),
	Rules.Item.RAGE_UP: Color("#ffcb70"),
	GUARD: Color("#d0c0ff"),
}

## Black-and-white for a slot another used item locks out (SD-07): the lock reads apart from a faded
## slot that only lacks stamina, a charge or the aiming phase.
const GRAYSCALE := preload("res://ui/grayscale.gdshader")
const LOCK_BACK := Color("#1b2433", 0.9)
const LOCK_FACE := Color("#e8edf5")

var item := 0
var dimmed := false
var locked := false
var charges := -1
## Edge length in pixels. Drawing uses this, not `size`, because a Control clamps `size` to its minimum size.
var edge := 30.0


func _init(item_id := 0, pixels := 30.0) -> void:
	item = item_id
	edge = pixels
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	custom_minimum_size = Vector2(pixels, pixels)
	size = Vector2(pixels, pixels)


func set_dimmed(value: bool) -> void:
	if dimmed != value:
		dimmed = value
		queue_redraw()


func set_locked(value: bool) -> void:
	if locked == value:
		return
	locked = value
	if locked:
		var shade := ShaderMaterial.new()
		shade.shader = GRAYSCALE
		material = shade
	else:
		material = null
	queue_redraw()


func set_charge_count(count: int) -> void:
	if charges != count:
		charges = count
		queue_redraw()


func _draw() -> void:
	# Locked fades further than a slot that only lacks stamina, under a larger padlock (SD-02 phase 5).
	var fade := 0.42 if locked else (0.58 if dimmed else 1.0)
	var base: Color = COLORS[item]
	var tint := Color(base.lightened(0.15), fade)
	draw_texture_rect(ICONS[item], Rect2(Vector2.ZERO, Vector2(edge, edge)), false, Color(1, 1, 1, fade))
	if charges >= 0:
		# The count stays opaque on a faded icon: it is the reason the slot is off (e.g. Bay recharge turns).
		_centered_text(str(charges), Vector2(edge - 4, edge - 2), 11, Color(base.lightened(0.45), 1.0))
	if locked:
		_draw_lock()


## Padlock over the middle of the faded icon, scaled with it (14 px wide on a 26 px slot), so a locked
## slot reads by shape at 640×360 and in grey (SD-02 phase 5; was a 9 px corner badge).
func _draw_lock() -> void:
	var k := edge / 26.0
	var centre := Vector2(edge * 0.5, edge * 0.55)
	draw_circle(centre, 8.0 * k, LOCK_BACK)
	var body := Rect2(centre + Vector2(-4.5, -0.5) * k, Vector2(9.0, 6.5) * k)
	draw_arc(centre + Vector2(0, -1.0) * k, 2.9 * k, PI, TAU, 12, LOCK_FACE, 1.7 * k, true)
	draw_rect(body, LOCK_FACE)


func _centered_text(value: String, baseline: Vector2, font_size: int, tint: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at := baseline - Vector2(width * 0.5, 0)
	draw_string_outline(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 2, Color("#1b2433", tint.a))
	draw_string(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, tint)
