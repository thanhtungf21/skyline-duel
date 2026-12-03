extends RefCounted

enum Id { ROOFTOP, SKYPORT, RAINBOW }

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
## Rainbow (test map after Gunny's 1021 "Cầu vồng"): one arch over a cloud bank, drawn with our own art.
## The arch is a row of thin columns so the existing Rect2 terrain and crater cuts work unchanged.
const RAINBOW_APEX_Y := 270.0
const RAINBOW_EDGE_Y := 350.0
const RAINBOW_COLUMN := 4.0
## Cloud base the arch stands on. It cannot be cut, as the main floor of the other maps.
const RAINBOW_FLOOR_Y := 420.0
const RAINBOW_FLOOR := Rect2(0, RAINBOW_FLOOR_Y, WIDTH, HEIGHT - RAINBOW_FLOOR_Y)
const RAINBOW_SPAWN_X := 150.0


static func terrain(map_id: Id) -> Array:
	match map_id:
		Id.SKYPORT:
			return SKYPORT_TERRAIN
		Id.RAINBOW:
			return rainbow_terrain()
	return ROOFTOP_TERRAIN


static func floor_bounds(map_id: Id) -> Rect2:
	match map_id:
		Id.SKYPORT:
			return SKYPORT_FLOOR
		Id.RAINBOW:
			return RAINBOW_FLOOR
	return ROOFTOP_FLOOR


static func spawn(map_id: Id, index: int) -> Vector2:
	var left := Vector2(150, ROOFTOP_Y)
	if map_id == Id.SKYPORT:
		left = Vector2(172, SKYPORT_LEFT.position.y)
	elif map_id == Id.RAINBOW:
		left = Vector2(RAINBOW_SPAWN_X, rainbow_ground(RAINBOW_SPAWN_X, 14.0))
	return left if index == 0 else Vector2(WIDTH - left.x, left.y)


## Top of the uncut arch at x: a parabola from RAINBOW_EDGE_Y at both sides up to RAINBOW_APEX_Y at the centre.
static func rainbow_arch_y(x: float) -> float:
	var t := (x - WIDTH / 2.0) / (WIDTH / 2.0)
	return RAINBOW_APEX_Y + (RAINBOW_EDGE_Y - RAINBOW_APEX_Y) * t * t


## Top of the column that holds x.
static func rainbow_column_top(x: float) -> float:
	var left := floorf(clampf(x, 0.0, WIDTH - 0.001) / RAINBOW_COLUMN) * RAINBOW_COLUMN
	return roundf(rainbow_arch_y(left + RAINBOW_COLUMN / 2.0))


## Standing height for a body of the given half width centred on x: the highest column under it.
static func rainbow_ground(x: float, half_width: float) -> float:
	var ground := INF
	var column := floorf((x - half_width) / RAINBOW_COLUMN) * RAINBOW_COLUMN
	while column < x + half_width:
		ground = minf(ground, rainbow_column_top(column + RAINBOW_COLUMN / 2.0))
		column += RAINBOW_COLUMN
	return ground


static func rainbow_terrain() -> Array:
	var shapes := [RAINBOW_FLOOR]
	var x := 0.0
	while x < WIDTH:
		var top := rainbow_column_top(x + RAINBOW_COLUMN / 2.0)
		shapes.append(Rect2(x, top, RAINBOW_COLUMN, RAINBOW_FLOOR_Y - top))
		x += RAINBOW_COLUMN
	return shapes
