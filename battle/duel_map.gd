extends RefCounted

enum Id { ROOFTOP, SKYPORT, RAINBOW, SKYTRAIN, WIND_TEMPLE }

const DEFAULT_MAP := Id.RAINBOW

## SD-12 GM-11: the field is 1.5 times the 960 × 540 view, as Gunny's maps are wider than its screen. Fighters keep
## their size; the camera scrolls. Every layout below is the old 960 × 540 layout times ART_SCALE, so the map art
## can keep drawing its decor in the old coordinates under a scale transform.
const ART_SCALE := 1.5
const VIEW_SIZE := Vector2(960, 540)
const WIDTH := 1440.0
const HEIGHT := 810.0
const ROOFTOP_Y := 642.0
const ROOFTOP_FLOOR := Rect2(0, ROOFTOP_Y, WIDTH, HEIGHT - ROOFTOP_Y)
const ROOFTOP_COVER := Rect2(654, 495, 132, 147)
const SKYPORT_Y := 621.0
const SKYPORT_FLOOR := Rect2(0, SKYPORT_Y, WIDTH, HEIGHT - SKYPORT_Y)
const SKYPORT_LEFT := Rect2(0, 549, 363, 72)
const SKYPORT_RIGHT := Rect2(1077, 549, 363, 72)
const SKYPORT_LEFT_LOADING := Rect2(378, 585, 108, 36)
const SKYPORT_RIGHT_LOADING := Rect2(954, 585, 108, 36)
const SKYPORT_TOWER := Rect2(642, 405, 156, 216)
const ROOFTOP_TERRAIN := [ROOFTOP_FLOOR, ROOFTOP_COVER]
const SKYPORT_TERRAIN := [SKYPORT_FLOOR, SKYPORT_LEFT, SKYPORT_RIGHT,
	SKYPORT_LEFT_LOADING, SKYPORT_RIGHT_LOADING, SKYPORT_TOWER]
## Rainbow (test map after Gunny's 1021 "Cầu vồng"): one arch over a cloud bank, drawn with our own art.
## The arch is a row of thin columns so the existing Rect2 terrain and crater cuts work unchanged.
const RAINBOW_APEX_Y := 405.0
const RAINBOW_EDGE_Y := 525.0
const RAINBOW_COLUMN := 4.0
## Cloud base the arch stands on. It cannot be cut, as the main floor of the other maps.
const RAINBOW_FLOOR_Y := 630.0
const RAINBOW_FLOOR := Rect2(0, RAINBOW_FLOOR_Y, WIDTH, HEIGHT - RAINBOW_FLOOR_Y)
const RAINBOW_SPAWN_X := 225.0
## SD-09 image maps: the ground PNG's alpha (> 100) is the one source for both the look and the collision.
## tools/alpha_to_terrain.py turns it into 4 px Rect2 columns in terrain.json: "fore" can be cut, "dead" cannot.
## There is no single main floor; a fighter with nothing below falls out and loses (MatchRules._settle).
const IMAGE_MAP_DIRS := {Id.SKYTRAIN: "res://art/maps/skytrain", Id.WIND_TEMPLE: "res://art/maps/wind-temple"}
## Standing spots from the approved layouts (gate A): train car roofs at y 610, temple plateaus at y 470.
const IMAGE_MAP_SPAWN := {Id.SKYTRAIN: Vector2(200, 610), Id.WIND_TEMPLE: Vector2(200, 470)}

static var _image_terrain := {}


static func terrain(map_id: Id) -> Array:
	match map_id:
		Id.SKYPORT:
			return SKYPORT_TERRAIN
		Id.RAINBOW:
			return rainbow_terrain()
		Id.SKYTRAIN, Id.WIND_TEMPLE:
			var layers := _image_layers(map_id)
			return layers.fore + layers.dead
	return ROOFTOP_TERRAIN


## Shapes no crater can cut (the temple's mountain foot, the train's cloud cushions).
static func indestructible(map_id: Id) -> Array:
	if IMAGE_MAP_DIRS.has(map_id):
		return _image_layers(map_id).dead.duplicate()
	return []


static func is_image_map(map_id: Id) -> bool:
	return IMAGE_MAP_DIRS.has(map_id)


static func _image_layers(map_id: Id) -> Dictionary:
	if not _image_terrain.has(map_id):
		var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			String(IMAGE_MAP_DIRS[map_id]).path_join("terrain.json")))
		var layers := {"fore": [], "dead": []}
		for key: String in layers:
			for r: Array in source[key]:
				layers[key].append(Rect2(r[0], r[1], r[2], r[3]))
		_image_terrain[map_id] = layers
	return _image_terrain[map_id]


static func floor_bounds(map_id: Id) -> Rect2:
	match map_id:
		Id.SKYPORT:
			return SKYPORT_FLOOR
		Id.RAINBOW:
			return RAINBOW_FLOOR
		Id.SKYTRAIN, Id.WIND_TEMPLE:
			return Rect2()
	return ROOFTOP_FLOOR


## SD-09 G7: Bến Mây (Skyport) tries a main floor that craters can dig through; falling out of it loses.
## Other maps keep an unbreakable bottom layer.
static func floor_breakable(map_id: Id) -> bool:
	return map_id == Id.SKYPORT


static func spawn(map_id: Id, index: int) -> Vector2:
	var left := Vector2(225, ROOFTOP_Y)
	if map_id == Id.SKYPORT:
		left = Vector2(258, SKYPORT_LEFT.position.y)
	elif map_id == Id.RAINBOW:
		left = Vector2(RAINBOW_SPAWN_X, rainbow_ground(RAINBOW_SPAWN_X, 14.0))
	elif IMAGE_MAP_SPAWN.has(map_id):
		left = IMAGE_MAP_SPAWN[map_id]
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
