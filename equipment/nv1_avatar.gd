extends RefCounted
## SK1 source canvas shared by the two NV1 outfits. The head crops already include
## the approved 25 px drop, and the outfit necks extend behind the chin by 18 px.
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const StyleB = preload("res://equipment/style_b_art.gd")
const HeadLayers = preload("res://equipment/head_layers.gd")
const LAYERS = preload("res://art/equipment/nv1/layers.json")
const ART := "res://art/equipment/nv1/"
const SOLE := Vector2(600, 1560)
const PIXEL := 59.0 / 1380.0
const HEAD_RECT := Rect2(389, 225, 422, 503)
## Legacy Model B bodies bridge onto SK1 until NV4/NV5 redraw them: collar line and width factor.
const LEGACY_COLLAR_Y := 728.0
const LEGACY_WIDEN := 1.15
const DEFAULT_IRIS := {"male": Color("#FF9F0F"), "female": Color("#06F5E0")}
## Shirts that stay stat gear and keep their battle art but are redrawn for NV: item id → layer suffix,
## drawn as `<frame>_<suffix>`. The Pilot set's shirt piece shares the Pilot shirt (SD-11 MB-22 A6, R1).
const NV_SHIRTS := {"shirt_pilot": "pilot", "piece_outfit_male_pilot_shirt": "pilot"}
const NV_SHIRT_ICONS := {"pilot": "pilot_icon"}

static var _textures: Dictionary[String, Texture2D] = {}


static func texture(layer: String) -> Texture2D:
	if not _textures.has(layer):
		_textures[layer] = load(ART.path_join(layer + ".png"))
	return _textures[layer]


## Every front figure draws here (SD-11 MB-22 A2). An empty slot shows the NV0e base part: base body
## for Áo, base hair for Tóc, the default iris for Mắt, nothing for Mặt, Nón, Kính. Legacy Model B
## Sets, hair, hats and glasses still bridge onto the SK1 canvas until NV3 and NV5 redraw them.
static func draw(canvas: CanvasItem, feet: Vector2, scale_factor: float, gear: Dictionary,
		items: Dictionary) -> void:
	var scale := PIXEL * scale_factor
	canvas.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE * scale, 0.0, feet - SOLE * scale))
	var frame: String = gear.get("frame", "male")
	for entry: Dictionary in layers(gear, items):
		if entry.has("layer"):
			_paint(canvas, entry.layer, entry.get("tint", Color.WHITE))
		elif entry.has("legacy_body"):
			_draw_legacy_body(canvas, frame, entry.legacy_body)
		else:
			_legacy_head_layer(canvas, entry.legacy_head, entry.index, entry.get("under_hat", false))
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## The draw order for one look, back to front, without drawing: `{"layer": name, "tint": color}`
## for NV1 art, `{"legacy_body": index}` for an old Set body, `{"legacy_head": slot, "index": i,
## "under_hat": bool}` for old hair, hat and glasses. `tests/avatar_stage.gd` checks it headless.
static func layers(gear: Dictionary, items: Dictionary) -> Array[Dictionary]:
	var order: Array[Dictionary] = []
	var frame: String = gear.get("frame", "male")
	var set_id: String = gear.get("outfit", "")
	var head_gear := gear
	var head_items := items
	if ProfileArt.SETS.has(set_id):
		# A Set covers the head with its own hair and hat, like a DDTank suit.
		var set_head: Dictionary = ProfileArt.SET_HEADS.get(set_id, {})
		head_gear = {"hair": set_head.get("hair", ""), "hat": set_head.get("hat", "")}
		head_items = items.duplicate()
		for slot in ["hair", "hat", "glasses"]:
			head_items.erase(slot)
	var helmet: Dictionary = head_items.get("hat", {})
	var occluded: Array = helmet.get("hides_slots", [])
	var hair: int = ProfileArt.HAIR_IDS.get(head_gear.get("hair", ""), 0)
	if "hair" not in occluded and head_gear.get("hair", "").is_empty() and frame == "female":
		order.append({"layer": "female_hair_back"})
	if items.has("shirt"):
		order.append({"layer": items.shirt.avatar_layer})
	elif ProfileArt.SETS.has(set_id):
		order.append({"legacy_body": ProfileArt.SETS[set_id]})
	elif NV_SHIRTS.has(gear.get("shirt", "")):
		order.append({"layer": "%s_%s" % [frame, NV_SHIRTS[gear.shirt]]})
	else:
		order.append({"layer": frame + "_body"})
	if not occluded.is_empty():
		order.append({"layer": helmet.avatar_layer})
		return order
	order.append({"layer": frame + "_head"})
	order.append({"layer": items.get("face", {}).get("avatar_layer", frame + "_face")})
	order.append({"layer": frame + "_whites"})
	order.append({"layer": frame + "_iris",
		"tint": Color(items.eyes.iris_color) if items.has("eyes") else DEFAULT_IRIS[frame]})
	order.append({"layer": frame + "_brows"})
	if head_items.has("glasses"):
		order.append({"layer": head_items.glasses.avatar_layer})
	else:
		order.append({"legacy_head": "glasses", "index": ProfileArt.GLASSES_IDS.get(head_gear.get("glasses", ""), -1)})
	var hat: int = ProfileArt.HAT_IDS.get(head_gear.get("hat", ""), 0)
	if head_items.has("hair"):
		order.append({"layer": head_items.hair.avatar_layer})
	elif head_gear.get("hair", "").is_empty():
		order.append({"layer": frame + "_hair"})
	else:
		order.append({"legacy_head": "hair", "index": hair, "under_hat": HeadLayers.flag("hat", hat, "hair_under_hat")})
	order.append({"legacy_head": "hat", "index": hat})
	return order


## The bag and shop thumbnail of a redrawn stat shirt, or null for any other item.
static func shirt_icon(item_id: String) -> Texture2D:
	return texture(NV_SHIRT_ICONS[NV_SHIRTS[item_id]]) if NV_SHIRTS.has(item_id) else null


static func _paint(canvas: CanvasItem, layer: String, tint := Color.WHITE) -> void:
	var origin: Array = LAYERS.data[layer]
	var sprite := texture(layer)
	canvas.draw_texture_rect(sprite, Rect2(Vector2(origin[0], origin[1]), sprite.get_size()), false, tint)


## Legacy Model B equipment keeps its old art until NV3. Map its head canvas to the SK1 head box.
static func _legacy_head_layer(canvas: CanvasItem, slot: String, index: int, under_hat := false) -> void:
	if HeadLayers.entry(slot, index).is_empty():
		return
	var sprite := HeadLayers.texture(slot, index, "front", under_hat)
	var ratio := HEAD_RECT.size / StyleB.FRONT_BOUNDS.size
	var source := HeadLayers.rect(slot, index, "front")
	var bounds := Rect2(HEAD_RECT.position + (source.position - StyleB.FRONT_BOUNDS.position) * ratio,
		source.size * ratio)
	canvas.draw_texture_rect(sprite, bounds, false)


static func _draw_legacy_body(canvas: CanvasItem, frame: String, body: int) -> void:
	if body < 0:
		_paint(canvas, frame + "_body")
		return
	var layer: Dictionary = StyleB.front_layers({"body": body, "hair": 0, "glasses": -1, "hat": 0})[0]
	var old_bounds: Rect2 = layer.rect
	var bounds := Rect2(SOLE + old_bounds.position / PIXEL, old_bounds.size / PIXEL)
	# Model B bodies stand about 580 px tall here against 845 for NV0e: stretch from the sole up to
	# the neck under the chin and widen a little, so the NV head sits on the collar (A2 bridge, option C).
	var stretch := Vector2(LEGACY_WIDEN, (SOLE.y - LEGACY_COLLAR_Y) / (SOLE.y - bounds.position.y))
	bounds = Rect2(SOLE + (bounds.position - SOLE) * stretch, bounds.size * stretch)
	if layer.region.has_area():
		canvas.draw_texture_rect_region(layer.texture, bounds, layer.region, Color.WHITE, false, true)
	else:
		canvas.draw_texture_rect(layer.texture, bounds, false)
