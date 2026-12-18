extends RefCounted

const DATA = preload("res://equipment/catalog.json")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const StyleB = preload("res://equipment/style_b_art.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const SHEETS := {
	"base": preload("res://art/equipment/base.png"),
	"hat": preload("res://art/equipment/hat.png"),
	"hat_chieftain": preload("res://art/equipment/body/chuan/hat_chieftain_front.png"),
	"hat_ny": preload("res://art/equipment/body/chuan/hat_ny_front.png"),
	"shirt": preload("res://art/equipment/shirt.png"),
	"glasses": preload("res://art/equipment/glasses.png"),
	"hair": preload("res://art/equipment/hair.png"),
	"faces": preload("res://art/equipment/faces.png"),
	"outfits_male": preload("res://art/equipment/outfits_male.png"),
	"brick": preload("res://art/equipment/arsenal/brick.png"),
	"minotaur": preload("res://art/equipment/arsenal/minotaur.png"),
	"boomerang": preload("res://art/equipment/arsenal/boomerang.png"),
	"grenade": preload("res://art/equipment/arsenal/grenade.png"),
	"cannon": preload("res://art/equipment/arsenal/cannon.png"),
	"dart": preload("res://art/equipment/arsenal/dart.png"),
	"medicine": preload("res://art/equipment/arsenal/medicine.png"),
	"arsenal": preload("res://art/equipment/arsenal/arsenal.png"),
	"lightning": preload("res://art/equipment/arsenal/lightning.png"),
	"tv": preload("res://art/equipment/arsenal/tv.png"),
	"fruit": preload("res://art/equipment/arsenal/fruit.png"),
}
const SLOTS := ["hat", "shirt", "glasses", "hair", "weapon", "outfit", "pants", "boots", "face", "eyes"]
## Long weapons sit at 45 degrees in square slots; the battle sprite stays horizontal.
const DIAGONAL_ICONS := {
	"weapon_cannon": preload("res://art/equipment/arsenal/icons/cannon.png"),
	"weapon_lightning": preload("res://art/equipment/arsenal/icons/lightning.png"),
	"weapon_grenade": preload("res://art/equipment/arsenal/icons/grenade.png"),
	"weapon_dart": preload("res://art/equipment/arsenal/icons/dart.png"),
}
const DEMO_DEFAULT_WEAPON := "weapon_lightning"
## Models with a style B head: both since MB-6 (shared body B, female face F2 and hair T1).
static var PLAYABLE_FRAMES: Array[String] = ["male", "female"]
const GENDER_NAMES := {"male": "Nam", "female": "Nữ"}
const DEMO_WEAPONS := [DEMO_DEFAULT_WEAPON, "weapon_cannon", "weapon_grenade", "weapon_brick", "weapon_minotaur",
	"weapon_boomerang"]
const QUEST_ITEMS := {
	"quest_cloud_dispatch": {"name": "Thư Bến Mây", "kind": "quest", "slot_type": "material",
		"group": "quest", "effect": "Vật phẩm được giao trong nhiệm vụ Bến Mây."},
}
const ARMOR_KITS := {"shirt_pilot": "outfit_male_pilot"}
## Gear stats a loadout can add up. guard is Hộ giáp (SD-16): shown, counted in Lực chiến and cuts damage in the match.
const STAT_KEYS := ["attack", "defence", "agility", "luck", "max_hp", "guard"]
## Cut keys an art entry may declare, as polygons in sheet pixels. Each cut becomes its own
## layer and is removed from the part's "main" layer.
const CUTS := ["back", "head", "arm", "far_arm"]
static var _prone_layers := {}

static var _textures: Dictionary = {}
static var _profile_icons: Dictionary = {}
## Set id → composed whole-figure thumbnail, or null to fall back to the body cut.
static var _set_icons: Dictionary = {}
static var _definitions: Dictionary = {}
static var _layers: Dictionary = {}


static func options(slot: String) -> Array:
	return DATA.data.slots.get(slot, [])


static func is_demo_visible(id: String) -> bool:
	return item(id).get("slot_type") != "weapon" or id in DEMO_WEAPONS


## Resolve the weapon for presentation and play without rewriting the saved loadout. A saved weapon
## the demo hides falls back to the demo default; no weapon stays empty, so the room can refuse to
## start until the player equips one in the bag.
static func demo_loadout(loadout: Dictionary) -> Dictionary:
	var result := loadout.duplicate()
	if String(result.get("weapon", "")).is_empty():
		result.erase("weapon")
	elif result.weapon not in DEMO_WEAPONS:
		result.weapon = DEMO_DEFAULT_WEAPON
	return result


static func offers() -> Array:
	return DATA.data.offers.filter(func(entry: Dictionary) -> bool: return can_equip(entry.item_id))


static func offer(item_id: String) -> Dictionary:
	if not can_equip(item_id):
		return {}
	for entry in DATA.data.offers:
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


## What a new profile wears: the Pilot shirt kit, redrawn for NV in A6 (SD-11 MB-22, 2026-12-18), and
## the default weapon.
static func profile_starter() -> Dictionary:
	var loadout := clothing_parts("shirt_pilot")
	loadout.weapon = DEMO_DEFAULT_WEAPON
	return loadout


## The standard battle test characters (user, 2026-12-15): both wear the model B Pilot set, the one outfit
## drawn for every B pose. Profiles start from profile_starter() instead. P1 is male with Short hair under the Pilot hat; P2 is female, bare-headed
## with Bob hair so the female head and hair read in every match.
static func starter(index := 0) -> Dictionary:
	var loadout := clothing_parts("shirt_pilot")
	loadout.merge({"hair": "hair_short" if index == 0 else "hair_bob",
		"weapon": DEMO_DEFAULT_WEAPON if index == 0 else "weapon_cannon"})
	if index == 0:
		loadout.hat = "piece_outfit_male_pilot_hat"
	else:
		loadout.frame = "female"
	return loadout


## The model an item was drawn for: "male", "female" or "" (SD-11 MB-22, 2026-12-18). It never
## blocks wearing: any piece, Sets included, goes on either model. DDTank 4.1 refuses on NeedSex
## instead (pnkl1999/DDTank41 @7fcb552, ddt/data/player/SelfInfo.as).
static func designed_for(id: String) -> String:
	return item(id).get("designed_for", "")


## The bag and shop line for a piece drawn for the other model, or "" when it was drawn for `body`.
static func cross_wear_note(id: String, body: String) -> String:
	var made := designed_for(id)
	if made.is_empty() or made == body:
		return ""
	return "Thiết kế cho %s · %s mặc được" % [String(GENDER_NAMES[made]).to_lower(), String(GENDER_NAMES[body]).to_lower()]


## The model a loadout is drawn on. A saved model with no playable head falls back to male.
static func frame(loadout: Dictionary) -> String:
	var body: String = loadout.get("frame", "male")
	return body if body in PLAYABLE_FRAMES else "male"


static func visible_art(loadout: Dictionary, slot: String) -> String:
	var item_id: String = loadout.get(slot, "")
	var definition := item(item_id)
	var avatar_only: bool = definition.get("avatar_only", false) or definition.get("full_avatar", false)
	if slot == "hair" and (item_id.is_empty() or avatar_only):
		return options(slot)[0].appearance_id
	return "" if avatar_only else definition.get("appearance_id", "")


## An id the catalog no longer defines (archived in SD-11 MB-22 A3) has no slot, so it is never wearable;
## its record stays in the profile.
static func can_equip(id: String) -> bool:
	if item(id).get("avatar_only", false):
		return true
	match item(id).get("slot_type", ""):
		"hat": return ProfileArt.HAT_IDS.has(id)
		"hair": return ProfileArt.HAIR_IDS.has(id)
		"glasses": return ProfileArt.GLASSES_IDS.has(id)
		"shirt": return ProfileArt.KITS.has(id)
		"outfit": return item(id).get("full_avatar", false) or ProfileArt.SETS.has(id)
		"weapon": return true
	return false


static func playable_loadout(loadout: Dictionary) -> Dictionary:
	var playable := {}
	var body := frame(loadout)
	for slot: String in SLOTS:
		var id: String = loadout.get(slot, "")
		if can_equip(id) and item(id).slot_type == slot:
			playable[slot] = id
	var kit := clothing_parts(playable.get("shirt", ""))
	if kit.has("pants") and kit.pants == loadout.get("pants") and kit.boots == loadout.get("boots"):
		playable.merge(kit)
	elif not item(playable.get("shirt", "")).get("avatar_only", false):
		playable.erase("shirt")
	if loadout.has("frame"):
		playable.frame = body
	return playable


## The front look (bag, character card, shop, waiting room): what the player wears, nothing added.
## Empty slots show the NV0e base clothes, hair and eyes (SD-11 MB-22 A2, docs/plan/sd-11-mb22-thay-avatar-cu.md).
static func fitting_look(loadout: Dictionary) -> Dictionary:
	var front := playable_loadout(loadout)
	front.frame = frame(loadout)
	return front


## NV1 pieces use the SK1 avatar canvas. The battle model still uses its own fitted gear.
## A full-avatar Set (`full_avatar`, SD-11) is one drawn character on that canvas; it is listed here
## so the battle model takes it off, but unlike `avatar_only` pieces it keeps the Set slot's stats.
static func avatar_items(loadout: Dictionary) -> Dictionary:
	var items := {}
	for slot: String in loadout:
		if slot == "frame":
			continue
		var definition := item(loadout[slot])
		if definition.get("avatar_only", false) or definition.get("full_avatar", false):
			items[slot] = definition
	return items


## The battle model has no NV1 or NV0e art yet: NV1 pieces and full-avatar Sets come off and a body
## with no shirt or Set wears the Pilot kit, until the battle character plan (MB-23) replaces it.
static func battle_look(loadout: Dictionary) -> Dictionary:
	var gear := loadout.duplicate()
	for slot: String in avatar_items(loadout):
		gear.erase(slot)
	var look := fitting_look(gear)
	if not look.has("shirt") and not look.has("outfit"):
		look.merge(clothing_parts("shirt_pilot"))
	return look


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


static func wears_clothing_parts(loadout: Dictionary, id: String) -> bool:
	var parts := clothing_parts(id)
	return not parts.is_empty() and parts.keys().all(func(slot: String) -> bool:
		return loadout.get(slot) == parts[slot])


static func weapon(loadout: Dictionary) -> Dictionary:
	return item(loadout.get("weapon", DEMO_DEFAULT_WEAPON))


static func stats(loadout: Dictionary) -> Dictionary:
	var total := {}
	for key in STAT_KEYS:
		total[key] = 0
	for item_id: String in loadout.values():
		var bonuses := item_stats(item_id)
		for key in STAT_KEYS:
			total[key] += int(bonuses.get(key, 0))
	return total


## Stats one wearable adds (SD-16): the slot's default from catalog.json `slot_stats`, with any key the item
## sets in its own `stats` replacing it (a gacha piece can carry better numbers). Pants, boots and weapons add none here.
static func item_stats(item_id: String) -> Dictionary:
	var definition := item(item_id)
	if definition.get("avatar_only", false):
		return {}
	var table: Variant = DATA.data.get("slot_stats", {}).get(definition.get("slot_type", ""), {})
	var stats: Dictionary = table.duplicate() if table is Dictionary else {}
	if not stats.is_empty() and definition.get("stats") is Dictionary:
		stats.merge(definition.stats, true)
	return stats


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


## Front body shown for a wearable Áo or Set, or -1. Indexes match ProfileArt.SETS.
static func _kit_body(part: String) -> int:
	if ProfileArt.KITS.has(part):
		return ProfileArt.KITS[part][1]
	return ProfileArt.SETS.get(part, -1)


## Áo thumbnail on a model B body: the cut drops the chin line and the collar tips the head covers.
const PILOT_ICON_REGION := Rect2(0, 54, 310, 300)
## A Set covers the head, so its thumbnail is the whole standing figure (body, face, Set hair and
## hat), composed from the layers StyleB.draw_front paints. Height in pixels of that thumbnail.
const SET_ICON_HEIGHT := 320.0


## One thumbnail per item for Bag, Shop and Forge, cut from the art the avatar wears.
static func icon(part: String) -> Texture2D:
	if DIAGONAL_ICONS.has(part):
		return DIAGONAL_ICONS[part]
	var definition := item(part)
	if definition.has("avatar_icon"):
		return Nv1.texture(definition.avatar_icon)
	if definition.has("avatar_layer"):
		return Nv1.texture(definition.avatar_layer)
	if definition.has("iris_color"):
		return Nv1.texture("female_iris")
	var redrawn := Nv1.item_icon(part)
	if redrawn != null:
		return redrawn
	var body := _kit_body(part)
	if body >= 0 and ProfileArt.SETS.has(part):
		if not _set_icons.has(part):
			_set_icons[part] = _set_icon(part)
		if _set_icons[part] != null:
			return _set_icons[part]
	if body >= 0:
		if not _profile_icons.has(part):
			var sprite := AtlasTexture.new()
			var own := body == 0 or StyleB.BODY_SHEETS.has(body)
			sprite.atlas = StyleB.front_sheet(body) if own else ProfileArt.FRONT
			sprite.region = PILOT_ICON_REGION if own else ProfileArt.FRONT_BODIES[body][0]
			sprite.filter_clip = true
			_profile_icons[part] = sprite
		return _profile_icons[part]
	if not part.is_empty() and ProfileArt.HAIR_IDS.has(part):
		if not _profile_icons.has(part):
			var sprite := AtlasTexture.new()
			sprite.atlas = StyleB.front_hair(ProfileArt.HAIR_IDS[part])
			sprite.region = Rect2(sprite.atlas.get_image().get_used_rect())
			sprite.filter_clip = true
			_profile_icons[part] = sprite
		return _profile_icons[part]
	if not part.is_empty() and ProfileArt.GLASSES_IDS.has(part):
		if not _profile_icons.has(part):
			var sprite := AtlasTexture.new()
			sprite.atlas = StyleB.front_glasses(ProfileArt.GLASSES_IDS[part])
			sprite.region = Rect2(sprite.atlas.get_image().get_used_rect())
			sprite.filter_clip = true
			_profile_icons[part] = sprite
		return _profile_icons[part]
	var region := ProfileArt.icon_region(part)
	if not region.has_area():
		return texture(part)
	if not _profile_icons.has(part):
		var sprite := AtlasTexture.new()
		sprite.atlas = ProfileArt.FRONT
		sprite.region = region
		sprite.filter_clip = true
		_profile_icons[part] = sprite
	return _profile_icons[part]


## The whole front figure of a Set, or null when its look cannot be drawn in style B.
static func _set_icon(outfit: String) -> Texture2D:
	var look := ProfileArt.look({"outfit": outfit})
	if look.is_empty() or not StyleB.applies(look):
		return null
	var layers := StyleB.front_layers(look)
	var bounds := Rect2()
	for index in range(layers.size()):
		var rect: Rect2 = layers[index].rect.abs()
		bounds = rect if index == 0 else bounds.merge(rect)
	var scale := SET_ICON_HEIGHT / bounds.size.y
	var canvas := Image.create_empty(ceili(bounds.size.x * scale), ceili(SET_ICON_HEIGHT), false, Image.FORMAT_RGBA8)
	for layer: Dictionary in layers:
		var image: Image = layer.texture.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		if layer.region.has_area():
			image = image.get_region(Rect2i(layer.region))
		var rect: Rect2 = layer.rect.abs()
		var size := Vector2i((rect.size * scale).round())
		if size.x < 1 or size.y < 1:
			continue
		image.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
		canvas.blend_rect(image, Rect2i(Vector2i.ZERO, size), Vector2i(((rect.position - bounds.position) * scale).round()))
	var used := canvas.get_used_rect()
	return ImageTexture.create_from_image(canvas.get_region(used) if used.has_area() else canvas)


static func icon_tint(part: String) -> Color:
	var definition := item(part)
	if definition.has("iris_color"):
		return Color(definition.iris_color)
	if definition.get("avatar_only", false) or definition.get("full_avatar", false) or Nv1.item_icon(part) != null:
		return Color.WHITE
	if _kit_body(part) >= 0 or (not part.is_empty() and ProfileArt.HAIR_IDS.has(part)) \
			or ProfileArt.icon_region(part).has_area() or ProfileArt.GLASSES_IDS.has(part) and not part.is_empty():
		return Color.WHITE
	return tint(part)


## Where a part's image lands in its bone's space, in rig units. Derived from the attach rule:
## the art's `anchor` pixel sits on the slot's skeleton anchor, at `scale` units per pixel.
static func bounds(part: String) -> Rect2:
	return _area(DATA.data.art[part], part)


## A named point of the base skeleton in rig units (feet at the origin, facing right).
static func skeleton_anchor(name: String) -> Vector2:
	var point: Array = DATA.data.skeleton.anchors[name]
	return Vector2(point[0], point[1])


## The attach rule of a part: {"bone": String, "anchor": String}. Parts are matched by their
## slot prefix, so "hat_aviator" follows the "hat" rule and "face_hurt" the "face" rule.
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
		var neck := anchor(part, "neck")
		var hip := neck.y * 0.43
		var knee := hip * 0.54
		var standing := layers(part)
		var pieces := {"hip": hip, "knee": knee, "torso": [],
			"left_thigh": [], "left_shin": [], "right_thigh": [], "right_shin": [], "far_arm": []}
		var body: Array[PackedVector2Array] = []
		for patch: Dictionary in standing.main:
			body.append(patch.points)
		if standing.has("far_arm"):
			for patch: Dictionary in standing.far_arm:
				pieces.far_arm.append(patch.points)
		else:
			for patch: Dictionary in standing.get("arm", []):
				var reflected: PackedVector2Array = patch.points.duplicate()
				for index in range(reflected.size()):
					reflected[index].x = 2.0 * neck.x - reflected[index].x
				for polygon in body:
					pieces.far_arm.append_array(Geometry2D.intersect_polygons(polygon, reflected))
				body = subtract(body, reflected)
		var limits := {"torso": Rect2(-100, -100, 200, 100 + hip + 0.3),
			"left_thigh": Rect2(-100, hip, 100, knee - hip + 0.5),
			"right_thigh": Rect2(0, hip, 100, knee - hip + 0.5),
			"left_shin": Rect2(-100, knee - 0.5, 100, 100),
			"right_shin": Rect2(0, knee - 0.5, 100, 100)}
		for polygon in body:
			for key in limits:
				var box: Rect2 = limits[key]
				var clip := PackedVector2Array([box.position, Vector2(box.end.x, box.position.y),
					box.end, Vector2(box.position.x, box.end.y)])
				pieces[key].append_array(Geometry2D.intersect_polygons(polygon, clip))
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
