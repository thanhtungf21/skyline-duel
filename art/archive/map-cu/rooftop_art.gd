extends Node2D

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const SKY_TOP := Color("#192844")
const SKY_BOTTOM := Color("#a96c77")
const DECK := Color("#182c3d")


var match_state: Rules


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2091
	# Decor keeps its 960 × 540 coordinates under the map's art scale (SD-12 GM-11); terrain is divided back.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * Maps.ART_SCALE)
	var width := Maps.WIDTH / Maps.ART_SCALE
	var height := Maps.ROOFTOP_Y / Maps.ART_SCALE
	draw_polygon(
		PackedVector2Array([Vector2.ZERO, Vector2(960, 0), Vector2(960, height), Vector2(0, height)]),
		PackedColorArray([SKY_TOP, SKY_TOP, SKY_BOTTOM, SKY_BOTTOM])
	)
	draw_circle(Vector2(748, 211), 92, Color("#ffd1a0", 0.07), true, -1, true)
	draw_circle(Vector2(748, 211), 77, Color("#ffd1a0", 0.10), true, -1, true)
	draw_circle(Vector2(748, 211), 63, Color("#efaf88"), true, -1, true)
	for index in range(12):
		var point := Vector2(rng.randf_range(15, 945), rng.randf_range(114, 260))
		draw_line(point, point + Vector2(rng.randf_range(38, 132), 0), Color("#ffdcc5", 0.18), 2)
	_buildings(rng, 44, 125, Color("#624f70"), Color("#a0808c"))
	_buildings(rng, 23, 85, Color("#313c57"), Color("#b78e7e"))

	draw_rect(Rect2(0, height, width, Maps.HEIGHT / Maps.ART_SCALE - height), DECK)
	draw_rect(Rect2(0, height, width, 4), Color("#7792a2"))
	draw_rect(Rect2(0, height + 4, width, 11), Color("#2a4359"))
	for x in range(12, 960, 32):
		draw_line(Vector2(x, height + 4), Vector2(x - 8, height + 14), Color("#3a5466"), 2)
	for x in range(24, 960, 48):
		draw_line(Vector2(x, height - 4), Vector2(x + 14, height - 4), Color("#aec0ca", 0.5))

	var cover := _old(Maps.ROOFTOP_COVER)
	if match_state != null and not Maps.ROOFTOP_COVER in match_state.terrain:
		for cut: Rect2 in match_state.terrain:
			if Maps.ROOFTOP_COVER.encloses(cut):
				var piece := _old(cut)
				draw_rect(piece, Color("#344964"))
				var ripped := piece.position.y > cover.position.y
				var trim := Color("#687584") if ripped else Color("#93a5b4")
				if ripped:
					draw_rect(Rect2(piece.position, Vector2(piece.size.x, minf(piece.size.y, 6.0))), Color("#202d44"))
				draw_rect(Rect2(piece.position, Vector2(piece.size.x, minf(piece.size.y, 2.0 if ripped else 4.0))), trim)
		return
	draw_rect(cover, Color("#202d44"))
	draw_rect(Rect2(cover.position + Vector2(5, 8), Vector2(78, 87)), Color("#344964"))
	draw_rect(Rect2(cover.position, Vector2(cover.size.x, 6)), Color("#93a5b4"))
	draw_rect(Rect2(cover.position + Vector2(16, 18), Vector2(56, 59)), Color("#24354d"))
	draw_rect(Rect2(cover.position + Vector2(19, 21), Vector2(50, 53)), Color("#6e8298"), false)
	for index in range(5):
		var vent := cover.position + Vector2(24, 27 + index * 9)
		draw_line(vent, vent + Vector2(40, 0), Color("#8192a6"), 2)
	draw_circle(cover.position + Vector2(9, 13), 2, Color("#ffd09b"))
	draw_circle(cover.position + Vector2(79, 13), 2, Color("#ffd09b"))


func _buildings(rng: RandomNumberGenerator, min_height: int, max_height: int, fill: Color, windows: Color) -> void:
	var x := -5
	var base := int(Maps.ROOFTOP_Y / Maps.ART_SCALE)
	while x < int(Maps.WIDTH / Maps.ART_SCALE):
		var width := rng.randi_range(28, 72)
		var roof := base - rng.randi_range(min_height, max_height)
		draw_rect(Rect2(x, roof, width, base - roof), fill)
		if rng.randf() > 0.55:
			draw_rect(Rect2(x + 8, roof - 7, width - 22, 7), fill)
			draw_line(Vector2(x + 14, roof - 7), Vector2(x + 14, roof - 23), fill, 2)
		for window_x in range(x + 8, x + width - 5, 11):
			for window_y in range(roof + 12, base - 8, 12):
				if rng.randf() > 0.58:
					draw_rect(Rect2(window_x, window_y, 3, 4), windows)
		x += width + rng.randi_range(4, 12)


## A map rectangle in the 960 × 540 decor coordinates.
func _old(rect: Rect2) -> Rect2:
	return Rect2(rect.position / Maps.ART_SCALE, rect.size / Maps.ART_SCALE)
