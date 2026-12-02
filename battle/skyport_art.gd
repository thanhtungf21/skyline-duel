extends Node2D

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const SKYPORT = preload("res://art/skyport.webp")
const EDGE := Color("#203d50")
const BRASS := Color("#ffca83")
const STEEL := Color("#416975")


var match_state: Rules


func _draw() -> void:
	draw_texture_rect(SKYPORT, Rect2(0, 0, Maps.WIDTH, Maps.HEIGHT), false)
	draw_rect(Rect2(0, 0, Maps.WIDTH, Maps.SKYPORT_Y), Color("#192c48", 0.50))

	_deck(Maps.SKYPORT_FLOOR, Color("#264956"))
	for x in range(24, 960, 64):
		draw_line(Vector2(x, 422), Vector2(x, 540), STEEL, 2)
		draw_rect(Rect2(x + 10, 427, 36, 4), Color("#63838a"))

	for bounds: Rect2 in [Maps.SKYPORT_LEFT, Maps.SKYPORT_RIGHT]:
		if not _draw_platform(bounds, STEEL):
			continue
		var start := bounds.get_center().x - 25.0
		for index in range(5):
			var stripe := Vector2(start + index * 10.0, bounds.position.y + 12.0)
			draw_line(stripe, stripe + Vector2(-5, 7), Color("#f4bc76"), 3.0, true)
	for x in [24, 64, 104, 194, 738, 828, 868, 908]:
		var side := Maps.SKYPORT_LEFT if x < 480 else Maps.SKYPORT_RIGHT
		if match_state != null and not side in match_state.terrain:
			continue
		draw_rect(Rect2(x, 386, 27, 8), Color("#203d50"))
		draw_rect(Rect2(x + 3, 388, 21, 2), Color("#92b0a6"))
	for bounds: Rect2 in [Maps.SKYPORT_LEFT_LOADING, Maps.SKYPORT_RIGHT_LOADING]:
		if not _draw_platform(bounds, Color("#6e5750")):
			continue
		var label_plate := Rect2(bounds.get_center() - Vector2(17, 0), Vector2(34, 7))
		draw_rect(label_plate, Color("#292f3d"))
		draw_rect(label_plate.grow(-2), Color("#deb17b"))
	if _draw_platform(Maps.SKYPORT_TOWER, STEEL):
		_tower()


## Paint any uncut platform using its usual decor. The remaining collision pieces show the crater.
func _draw_platform(bounds: Rect2, fill: Color) -> bool:
	if match_state == null or bounds in match_state.terrain:
		_deck(bounds, fill)
		return true
	for piece: Rect2 in match_state.terrain:
		if bounds.encloses(piece):
			draw_rect(piece, fill)
			var ripped := piece.position.y > bounds.position.y
			var trim := Color("#a37f61") if ripped else BRASS
			if ripped:
				draw_rect(Rect2(piece.position, Vector2(piece.size.x, minf(piece.size.y, 6.0))), EDGE)
			draw_rect(Rect2(piece.position, Vector2(piece.size.x, minf(piece.size.y, 2.0 if ripped else 3.0))), trim)
	return false


func _deck(bounds: Rect2, fill: Color) -> void:
	draw_rect(bounds, fill)
	draw_rect(Rect2(bounds.position, Vector2(bounds.size.x, 4)), BRASS)
	draw_rect(Rect2(bounds.position + Vector2(0, 4), Vector2(bounds.size.x, 6)), EDGE)
	draw_line(bounds.position, Vector2(bounds.position.x, bounds.end.y), EDGE, 2)
	draw_line(Vector2(bounds.end.x, bounds.position.y), bounds.end, EDGE, 2)


func _tower() -> void:
	var bounds := Maps.SKYPORT_TOWER
	draw_rect(Rect2(435, 282, 90, 121), EDGE)
	draw_rect(Rect2(443, 288, 74, 108), Color("#557e80"))
	draw_line(Vector2(450, 398), Vector2(509, 291), Color("#355661"), 5, true)
	draw_line(Vector2(510, 398), Vector2(451, 291), Color("#355661"), 5, true)
	draw_circle(Vector2(480, 338), 29, EDGE, true, -1, true)
	draw_circle(Vector2(480, 338), 24, BRASS, true, -1, true)
	draw_circle(Vector2(480, 338), 20, Color("#326269"), true, -1, true)
	for index in range(6):
		var direction := Vector2.from_angle(TAU * index / 6.0)
		draw_line(Vector2(480, 338) + direction * 6,
			Vector2(480, 338) + direction.rotated(0.38) * 17, Color("#8cc3ae"), 4, true)
	draw_circle(Vector2(480, 338), 4, BRASS, true, -1, true)
	for x in [441, 519]:
		for y in [289, 392]:
			draw_circle(Vector2(x, y), 3, BRASS, true, -1, true)
