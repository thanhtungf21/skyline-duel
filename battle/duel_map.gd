extends RefCounted

## Both maps are image maps. Wind Temple is the default and the one to finish the match mechanics on.
## Rooftop, Skyport and Rainbow (code-drawn prototypes) are archived in art/archive/map-cu/ (2026-12-14).
enum Id { WIND_TEMPLE, SKYTRAIN }

const DEFAULT_MAP := Id.WIND_TEMPLE
## Names per Id, shared by the room and the match HUD minimap.
const NAMES := ["Đền Đỉnh Gió", "Đoàn Tàu Mây"]
const SHORT_NAMES := ["Đền Gió", "Tàu Mây"]

## SD-12 GM-11: the field is 1.5 times the 960 × 540 view, as Gunny's maps are wider than its screen. Fighters keep
## their size; the camera scrolls.
const ART_SCALE := 1.5
const VIEW_SIZE := Vector2(960, 540)
const WIDTH := 1440.0
const HEIGHT := 810.0
## SD-09 image maps: the ground PNG's alpha (> 100) is the one source for both the look and the collision.
## tools/alpha_to_terrain.py turns it into 4 px Rect2 columns in terrain.json: "fore" can be cut, "dead" cannot.
## There is no single main floor; a fighter with nothing below falls out and loses (MatchRules._settle).
const IMAGE_MAP_DIRS := {Id.SKYTRAIN: "res://art/maps/skytrain", Id.WIND_TEMPLE: "res://art/maps/wind-temple"}
## Standing spots from the approved layouts (gate A): train car roofs at y 610, temple plateaus at y 470.
const IMAGE_MAP_SPAWN := {Id.SKYTRAIN: Vector2(200, 610), Id.WIND_TEMPLE: Vector2(200, 470)}

static var _image_terrain := {}


static func terrain(map_id: Id) -> Array:
	var layers := _image_layers(map_id)
	return layers.fore + layers.dead


## Shapes no crater can cut (the temple's mountain foot, the train's cloud cushions).
static func indestructible(map_id: Id) -> Array:
	return _image_layers(map_id).dead.duplicate()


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


static func spawn(map_id: Id, index: int) -> Vector2:
	var left: Vector2 = IMAGE_MAP_SPAWN[map_id]
	return left if index == 0 else Vector2(WIDTH - left.x, left.y)
