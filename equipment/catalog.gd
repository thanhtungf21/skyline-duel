extends RefCounted

const DATA = preload("res://equipment/catalog.json")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")
const SHEETS := {
	"base": preload("res://art/equipment/base.png"),
	"hat": preload("res://art/equipment/hat.png"),
	"shirt": preload("res://art/equipment/shirt.png"),
	"glasses": preload("res://art/equipment/glasses.png"),
	"hair": preload("res://art/equipment/hair.png"),
	"weapon": preload("res://art/equipment/weapon.png"),
	"faces": preload("res://art/equipment/faces.png"),
	"outfits_male": preload("res://art/equipment/outfits_male.png"),
	"outfits_female": preload("res://art/equipment/outfits_female.png"),
	"courier_front": preload("res://art/equipment/courier_front.png"),
	"brick": preload("res://art/equipment/arsenal/brick.png"),
	"grenade": preload("res://art/equipment/arsenal/grenade.png"),
	"cannon": preload("res://art/equipment/arsenal/cannon.png"),
	"dart": preload("res://art/equipment/arsenal/dart.png"),
	"medicine": preload("res://art/equipment/arsenal/medicine.png"),
	"arsenal": preload("res://art/equipment/arsenal/arsenal.png"),
	"lightning": preload("res://art/equipment/arsenal/lightning.png"),
	"tv": preload("res://art/equipment/arsenal/tv.png"),
	"fruit": preload("res://art/equipment/arsenal/fruit.png"),
}
const SLOTS := ["hat", "shirt", "glasses", "hair", "weapon", "outfit", "pants", "boots"]
const QUEST_ITEMS := {
	"quest_cloud_dispatch": {"name": "Thư Bến Mây", "kind": "quest", "slot_type": "material",
		"group": "quest", "effect": "Vật phẩm được giao trong nhiệm vụ Bến Mây."},
}
const ARMOR_KITS := {"shirt_pilot": "outfit_male_pilot", "shirt_scout": "outfit_male_captain",
	"shirt_quilt": "outfit_male_mechanic", "shirt_utility": "outfit_male_scout",
	"shirt_commander": "outfit_male_captain"}
const STAT_KEYS := ["attack", "defence", "agility", "max_hp"]
## Cut keys an art entry may declare, as polygons in sheet pixels. Each cut becomes its own
## layer and is removed from the part's "main" layer.
const CUTS := ["back", "head", "arm", "far_arm"]
static var _prone_layers := {}

static var _textures: Dictionary = {}
static var _definitions: Dictionary = {}
static var _layers: Dictionary = {}


static func options(slot: String) -> Array:
	return DATA.data.slots.get(slot, [])


static func offers() -> Array:
	return DATA.data.offers


static func offer(item_id: String) -> Dictionary:
	for entry in offers():
		if entry.item_id == item_id:
			return entry
	return {}


static func item(item_id: String) -> Dictionary:
	if QUEST_ITEMS.has(item_id):
		return QUEST_ITEMS[item_id]
	if _definitions.is_empty():
		for slot in SLOTS:
			for definition: Dictionary in options(slot):
				_definitions[definition.item_id] = definition
		for outfit: Dictionary in options("outfit"):
			for part: Dictionary in Wardrobe.parts(outfit):
				_definitions[part.item_id] = part
	return _definitions.get(item_id, {})


static func starter(index := 0) -> Dictionary:
	var loadout := {}
	for slot in SLOTS:
		if options(slot).is_empty() or slot == "outfit":
			continue
		loadout[slot] = options(slot)[index].item_id
	return loadout


static func visible_art(loadout: Dictionary, slot: String) -> String:
	var item_id: String = loadout.get(slot, "")
	if item_id.is_empty() and slot == "hair":
		return options(slot)[0].appearance_id
	return item(item_id).get("appearance_id", "")


static func fitting_look(loadout: Dictionary) -> Dictionary:
	if loadout.has("frame") or loadout.has("outfit"):
		return loadout
	var front := loadout.duplicate()
	front.frame = "male"
	return front


## Presets fill the six wearable slots using actual owned items. Keep the preset ID
## for the original profile format and to identify the frame used by the saved look.
static func clothing_parts(id: String) -> Dictionary:
	var shirt := item(id)
	if shirt.get("slot_type") != "shirt":
		return {}
	var parts := {"shirt": id}
	var outfit: String = shirt.get("wardrobe_set", ARMOR_KITS.get(id, ""))
	if not outfit.is_empty():
		for slot in ["pants", "boots"]:
			parts[slot] = Wardrobe.part_id(outfit, slot)
	return parts


static func matches_outfit(loadout: Dictionary, outfit: String) -> bool:
	return loadout.get("outfit") == outfit


static func weapon(loadout: Dictionary) -> Dictionary:
	return item(loadout.get("weapon", "weapon_standard"))


static func is_standard_weapon(id: String) -> bool:
	return item(id).get("weapon_id") == "standard"


static func weapon_base_id(id: String) -> String:
	return "weapon_standard" if is_standard_weapon(id) else id


static func stats(loadout: Dictionary) -> Dictionary:
	var total := {"attack": 0, "defence": 0, "agility": 0, "max_hp": 0}
	for item_id: String in loadout.values():
		var bonuses: Dictionary = item(item_id).get("stats", {})
		for key in STAT_KEYS:
			total[key] += int(bonuses.get(key, 0))
	return total


static func texture(part: String) -> Texture2D:
	if Wardrobe.is_piece(part):
		return Wardrobe.icon(part)
	if not _textures.has(part):
		var definition: Dictionary = DATA.data.art[part]
		var sprite := AtlasTexture.new()
		sprite.atlas = SHEETS[definition.sheet]
		sprite.region = _rect(definition.region)
		sprite.filter_clip = true
		_textures[part] = sprite
	return _textures[part]


## Where a part's image lands in its bone's space, in rig units. Derived from the attach rule:
## the art's `anchor` pixel sits on the slot's skeleton anchor, at `scale` units per pixel.
static func bounds(part: String) -> Rect2:
	return _area(DATA.data.art[part], part)


## A named point of the base skeleton in rig units (feet at the origin, facing right).
static func skeleton_anchor(name: String) -> Vector2:
	var point: Array = DATA.data.skeleton.anchors[name]
	return Vector2(point[0], point[1])


## The attach rule of a part: {"bone": String, "anchor": String}. Parts are matched by their
## slot prefix, so "hat_scout" follows the "hat" rule and "face_hurt" the "face" rule.
static func attach_rule(part: String) -> Dictionary:
	var rules: Dictionary = DATA.data.skeleton.slots
	if rules.has(part):
		return rules[part]
	var prefix := part.get_slice("_", 0)
	return rules.get(prefix, {})


static func tint(part: String) -> Color:
	if Wardrobe.is_piece(part):
		return Color.WHITE
	return Color(DATA.data.art[part].get("tint", "#ffffff"))


static func sheet(part: String) -> Texture2D:
	return SHEETS[DATA.data.art[part].sheet]


## Layers of a part in rig units: {"main": [piece], "back": [piece], "arm": [piece]}, where
## a piece is {"points": PackedVector2Array, "uvs": PackedVector2Array}. Missing cuts are absent.
static func layers(part: String) -> Dictionary:
	if part.is_empty():
		return {}
	if _layers.has(part):
		return _layers[part]
	var definition: Dictionary = DATA.data.art[part]
	var region := _rect(definition.region)
	var main: Array[PackedVector2Array] = [PackedVector2Array([region.position,
		Vector2(region.end.x, region.position.y), region.end, Vector2(region.position.x, region.end.y)])]
	var result := {}
	for key in CUTS:
		if not definition.has(key):
			continue
		var cut := _points(definition[key])
		var inside: Array[PackedVector2Array] = []
		for polygon in main:
			inside.append_array(Geometry2D.intersect_polygons(polygon, cut))
		result[key] = _pieces(part, inside)
		main = subtract(main, cut)
	result["main"] = _pieces(part, main)
	_layers[part] = result
	return result


static func prone_layers(part: String) -> Dictionary:
	if not _prone_layers.has(part):
		var hip := anchor(part, "neck").y * 0.43
		var pieces := {"hip": hip, "torso": [], "left": [], "right": []}
		var limits := {"torso": Rect2(-100, -100, 200, 100 + hip + 0.3),
			"left": Rect2(-100, hip, 100, 100), "right": Rect2(0, hip, 100, 100)}
		for patch: Dictionary in layers(part).main:
			for key in limits:
				var box: Rect2 = limits[key]
				var clip := PackedVector2Array([box.position, Vector2(box.end.x, box.position.y),
					box.end, Vector2(box.position.x, box.end.y)])
				pieces[key].append_array(Geometry2D.intersect_polygons(patch.points, clip))
		_prone_layers[part] = pieces
	return _prone_layers[part]


## A declared polygon or point list of a part, converted from sheet pixels to rig units.
static func local_points(part: String, key: String) -> PackedVector2Array:
	var definition: Dictionary = DATA.data.art.get(part, {})
	if not definition.has(key):
		return PackedVector2Array()
	var values: Array = definition[key]
	var points := _points([values] if values[0] is float or values[0] is int else values)
	for index in range(points.size()):
		points[index] = _to_local(definition, points[index], part)
	return points


## A colour declared on an art entry, such as the sleeve colour used for the shoulder joint.
static func color(part: String, key: String) -> Color:
	if Wardrobe.is_piece(part):
		var source := part.trim_prefix("piece_").rsplit("_", false, 1)[0]
		return color(source, key)
	var definition: Dictionary = DATA.data.art.get(part, {})
	return Color(definition[key]) if definition.has(key) else Color.TRANSPARENT


static func anchor(part: String, key: String) -> Vector2:
	var points := local_points(part, key)
	return points[0] if not points.is_empty() else Vector2.ZERO


## Sheet UVs for points given in a part's rig units.
static func uvs(part: String, points: PackedVector2Array) -> PackedVector2Array:
	var definition: Dictionary = DATA.data.art[part]
	var region := _rect(definition.region)
	var area := _area(definition, part)
	var size := Vector2(sheet(part).get_size())
	var result := PackedVector2Array()
	result.resize(points.size())
	for index in range(points.size()):
		result[index] = (region.position + (points[index] - area.position) * region.size / area.size) / size
	return result


## Removes `cut` from every polygon, dropping holes. Cuts are drawn to reach past an edge, so a
## hole only appears when a cut lies fully inside a polygon.
static func subtract(polygons: Array[PackedVector2Array], cut: PackedVector2Array) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for polygon in polygons:
		for piece in Geometry2D.clip_polygons(polygon, cut):
			if not Geometry2D.is_polygon_clockwise(piece):
				result.append(piece)
	return result


static func _pieces(part: String, polygons: Array[PackedVector2Array]) -> Array[Dictionary]:
	var definition: Dictionary = DATA.data.art[part]
	var size := Vector2(sheet(part).get_size())
	var result: Array[Dictionary] = []
	for polygon in polygons:
		var points := PackedVector2Array()
		var coords := PackedVector2Array()
		for point in polygon:
			points.append(_to_local(definition, point, part))
			coords.append(point / size)
		result.append({"points": points, "uvs": coords})
	return result


static func _to_local(definition: Dictionary, point: Vector2, part: String) -> Vector2:
	var region := _rect(definition.region)
	var area := _area(definition, part)
	return area.position + (point - region.position) * area.size / region.size


static func _area(definition: Dictionary, part := "") -> Rect2:
	if definition.has("bounds"):
		return _rect(definition.bounds)
	var region := _rect(definition.region)
	var scale: float = definition.scale
	var target := skeleton_anchor(attach_rule(part).anchor)
	var origin := target - (Vector2(definition.anchor[0], definition.anchor[1]) - region.position) * scale
	return Rect2(origin, region.size * scale)



static func _points(values: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for value: Array in values:
		points.append(Vector2(value[0], value[1]))
	return points


static func _rect(values: Array) -> Rect2:
	return Rect2(values[0], values[1], values[2], values[3])
