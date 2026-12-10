extends RefCounted
## Model B hair, hat and glasses layers, read from art/equipment/body/chuan/layers.json (SD-11 MB-15).
##
## Each look (a hairstyle, a hat) has a number, the catalog items that wear it and, per view ("side",
## "front"), a texture cropped from its head canvas: `origin` is the crop's top-left on the canvas and
## `size` its extent, both in canvas pixels; `scale` is canvas pixels per texture pixel. A new hat is a
## new entry and its images: no drawing code changes. Glasses (MB-14) use the same table but their
## numbers are the ones ProfileArt.GLASSES_IDS gives, so they are not in `_ids`; a glasses number
## with no entry (Kính Lam, Kính Tím until they are redrawn) still draws from the old atlas.
const DIR := "res://art/equipment/body/chuan/"
const DATA = preload("res://art/equipment/body/chuan/layers.json")
const VIEWS := ["side", "front"]

## Catalog item id → look number, per slot. Shared dictionaries, so ProfileArt.HAIR_IDS and HAT_IDS
## see looks added with `add`. "" is the empty slot (number 0).
static var _ids := {"hair": _index("hair"), "hat": _index("hat")}
static var _by_number := {}
static var _textures := {}


static func ids(slot: String) -> Dictionary:
	return _ids[slot]


static func table() -> Dictionary:
	return DATA.data


static func canvas(view: String) -> Vector2:
	var size: Array = DATA.data.canvas[view]
	return Vector2(size[0], size[1])


## The entry of look `number` in `slot`, or {} when the table has none.
static func entry(slot: String, number: int) -> Dictionary:
	if _by_number.is_empty():
		for each: String in ["hair", "hat", "glasses"]:
			_by_number[each] = {}
			var looks: Dictionary = DATA.data[each]
			for id: String in looks:
				_by_number[each][int(looks[id].index)] = looks[id]
	return _by_number[slot].get(number, {})


## Drawn on the B head: an entry with both views. Hat 0 is no hat.
static func has_look(slot: String, number: int) -> bool:
	if slot == "hat" and number == 0:
		return true
	var look := entry(slot, number)
	return VIEWS.all(func(view: String) -> bool: return look.has(view))


## Texture of one view of a look; `under_hat` picks the hair cut to sit under a hat, when it has one.
static func texture(slot: String, number: int, view: String, under_hat := false) -> Texture2D:
	var layer: Dictionary = entry(slot, number)[view]
	var file: String = layer.get("under_hat", layer.texture) if under_hat else layer.texture
	if not _textures.has(file):
		_textures[file] = load(file if file.begins_with("res://") else DIR + file)
	return _textures[file]


## Where the view's crop sits on its head canvas, in canvas pixels.
static func rect(slot: String, number: int, view: String) -> Rect2:
	var layer: Dictionary = entry(slot, number)[view]
	return Rect2(layer.origin[0], layer.origin[1], layer.size[0], layer.size[1])


static func flag(slot: String, number: int, name: String) -> bool:
	return number != 0 and bool(entry(slot, number).get(name, false))


## Register a look at run time (tests use it for a stand-in hat); `look` has the table's shape.
static func add(slot: String, id: String, look: Dictionary) -> void:
	DATA.data[slot][id] = look
	_by_number.clear()
	for item: String in look.get("items", []):
		_ids[slot][item] = int(look.index)


static func remove(slot: String, id: String) -> void:
	var look: Dictionary = DATA.data[slot].get(id, {})
	DATA.data[slot].erase(id)
	_by_number.clear()
	for item: String in look.get("items", []):
		_ids[slot].erase(item)


static func _index(slot: String) -> Dictionary:
	var result := {"": 0}
	var looks: Dictionary = DATA.data[slot]
	for id: String in looks:
		for item: String in looks[id].items:
			result[item] = int(looks[id].index)
	return result
