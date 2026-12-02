extends RefCounted

const DATA = preload("res://equipment/catalog.json")
const SHEETS := {
	"base": preload("res://art/equipment/base.png"),
	"hat": preload("res://art/equipment/hat.png"),
	"shirt": preload("res://art/equipment/shirt.png"),
	"glasses": preload("res://art/equipment/glasses.png"),
	"hair": preload("res://art/equipment/hair.png"),
	"weapon": preload("res://art/equipment/weapon.png"),
}
const SLOTS := ["hat", "shirt", "glasses", "hair", "weapon"]
const STAT_KEYS := ["attack", "defence", "agility", "max_hp"]

static var _textures: Dictionary = {}
static var _definitions: Dictionary = {}


static func options(slot: String) -> Array:
	return DATA.data.slots.get(slot, [])


static func item(item_id: String) -> Dictionary:
	if _definitions.is_empty():
		for slot in SLOTS:
			for definition: Dictionary in options(slot):
				_definitions[definition.item_id] = definition
	return _definitions.get(item_id, {})


static func starter(index := 0) -> Dictionary:
	var loadout := {}
	for slot in SLOTS:
		loadout[slot] = options(slot)[index].item_id
	return loadout


static func visible_art(loadout: Dictionary, slot: String) -> String:
	var item_id: String = loadout.get(slot, "")
	if item_id.is_empty() and slot in ["hair", "weapon"]:
		return options(slot)[0].appearance_id
	return item(item_id).get("appearance_id", "")


static func stats(loadout: Dictionary) -> Dictionary:
	var total := {"attack": 0, "defence": 0, "agility": 0, "max_hp": 0}
	for item_id: String in loadout.values():
		var bonuses: Dictionary = item(item_id).get("stats", {})
		for key in STAT_KEYS:
			total[key] += int(bonuses.get(key, 0))
	return total


static func texture(part: String) -> Texture2D:
	if not _textures.has(part):
		var definition: Dictionary = DATA.data.art[part]
		var sprite := AtlasTexture.new()
		sprite.atlas = SHEETS[definition.sheet]
		sprite.region = _rect(definition.region)
		sprite.filter_clip = true
		_textures[part] = sprite
	return _textures[part]


static func bounds(part: String) -> Rect2:
	return _rect(DATA.data.art[part].bounds)


static func _rect(values: Array) -> Rect2:
	return Rect2(values[0], values[1], values[2], values[3])
