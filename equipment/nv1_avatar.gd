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
const DEFAULT_IRIS := {"male": Color("#FF9F0F"), "female": Color("#06F5E0")}

static var _textures: Dictionary[String, Texture2D] = {}


static func texture(layer: String) -> Texture2D:
	if not _textures.has(layer):
		_textures[layer] = load(ART.path_join(layer + ".png"))
	return _textures[layer]


static func draw(canvas: CanvasItem, feet: Vector2, scale_factor: float, gear: Dictionary,
		items: Dictionary) -> void:
	var scale := PIXEL * scale_factor
	canvas.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE * scale, 0.0, feet - SOLE * scale))
	var frame: String = gear.get("frame", "male")
	var helmet: Dictionary = items.get("hat", {})
	var occluded: Array = helmet.get("hides_slots", [])
	var hair: int = ProfileArt.HAIR_IDS.get(gear.get("hair", ""), 0)
	if "hair" not in occluded and gear.get("hair", "").is_empty() and frame == "female":
		_paint(canvas, "female_hair_back")
	if items.has("shirt"):
		_paint(canvas, items.shirt.avatar_layer)
	elif gear.has("shirt"):
		_draw_legacy_body(canvas, gear)
	else:
		_paint(canvas, frame + "_body")
	if not occluded.is_empty():
		_paint(canvas, helmet.avatar_layer)
	else:
		_paint(canvas, frame + "_head")
		_paint(canvas, items.get("face", {}).get("avatar_layer", frame + "_face"))
		_paint(canvas, frame + "_whites")
		_paint(canvas, frame + "_iris", Color(items.eyes.iris_color) if items.has("eyes") else DEFAULT_IRIS[frame])
		_paint(canvas, frame + "_brows")
		if items.has("glasses"):
			_paint(canvas, items.glasses.avatar_layer)
		else:
			_legacy_head_layer(canvas, "glasses", ProfileArt.GLASSES_IDS.get(gear.get("glasses", ""), -1))
		var hat: int = ProfileArt.HAT_IDS.get(gear.get("hat", ""), 0)
		if items.has("hair"):
			_paint(canvas, items.hair.avatar_layer)
		elif gear.get("hair", "").is_empty():
			_paint(canvas, frame + "_hair")
		else:
			_legacy_head_layer(canvas, "hair", hair, HeadLayers.flag("hat", hat, "hair_under_hat"))
		_legacy_head_layer(canvas, "hat", hat)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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


static func _draw_legacy_body(canvas: CanvasItem, gear: Dictionary) -> void:
	var body := ProfileArt.kit_index(gear)
	if body < 0:
		_paint(canvas, String(gear.get("frame", "male")) + "_body")
		return
	var layer: Dictionary = StyleB.front_layers({"body": body, "hair": 0, "glasses": -1, "hat": 0})[0]
	var old_bounds: Rect2 = layer.rect
	var bounds := Rect2(SOLE + old_bounds.position / PIXEL, old_bounds.size / PIXEL)
	if layer.region.has_area():
		canvas.draw_texture_rect_region(layer.texture, bounds, layer.region, Color.WHITE, false, true)
	else:
		canvas.draw_texture_rect(layer.texture, bounds, false)
