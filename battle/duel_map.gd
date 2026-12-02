extends RefCounted

enum Id { ROOFTOP, SKYPORT }

const WIDTH := 960.0
const HEIGHT := 540.0
const ROOFTOP_Y := 428.0
const ROOFTOP_FLOOR := Rect2(0, ROOFTOP_Y, WIDTH, HEIGHT - ROOFTOP_Y)
const ROOFTOP_COVER := Rect2(436, 330, 88, 98)
const SKYPORT_Y := 414.0
const SKYPORT_FLOOR := Rect2(0, SKYPORT_Y, WIDTH, HEIGHT - SKYPORT_Y)
const SKYPORT_LEFT := Rect2(0, 366, 242, 48)
const SKYPORT_RIGHT := Rect2(718, 366, 242, 48)
const SKYPORT_LEFT_LOADING := Rect2(252, 390, 72, 24)
const SKYPORT_RIGHT_LOADING := Rect2(636, 390, 72, 24)
const SKYPORT_TOWER := Rect2(428, 270, 104, 144)
const ROOFTOP_TERRAIN := [ROOFTOP_FLOOR, ROOFTOP_COVER]
const SKYPORT_TERRAIN := [SKYPORT_FLOOR, SKYPORT_LEFT, SKYPORT_RIGHT,
	SKYPORT_LEFT_LOADING, SKYPORT_RIGHT_LOADING, SKYPORT_TOWER]


static func terrain(map_id: Id) -> Array:
	return SKYPORT_TERRAIN if map_id == Id.SKYPORT else ROOFTOP_TERRAIN


static func floor_bounds(map_id: Id) -> Rect2:
	return SKYPORT_FLOOR if map_id == Id.SKYPORT else ROOFTOP_FLOOR


static func spawn(map_id: Id, index: int) -> Vector2:
	var left := Vector2(172, SKYPORT_LEFT.position.y) if map_id == Id.SKYPORT else Vector2(150, ROOFTOP_Y)
	return left if index == 0 else Vector2(WIDTH - left.x, left.y)
