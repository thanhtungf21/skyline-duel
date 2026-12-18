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
## Items that keep their stat gear or Model B battle art but are redrawn for NV: item id → art key.
## Layers are `<frame>_<key>` (front), `<frame>_<key>_back` (drawn behind the shirt) and
## `<frame>_<key>_mask` (a hat's hair cut in alpha: opaque keeps, clear or outside cuts), whichever
## exist; `<key>_icon` is the bag and shop thumbnail. Set pieces share their item's art
## (SD-11 MB-22: A6 Pilot shirt from R1, A4 trial batch from R2).
const NV_ART := {
	"shirt_pilot": "pilot", "piece_outfit_male_pilot_shirt": "pilot",
	"hair_short": "hair_short", "hair_bob": "hair_bob",
	"hat_aviator": "hat_aviator", "piece_outfit_male_pilot_hat": "hat_aviator",
	"glasses_round": "glasses_round",
}

static var _textures: Dictionary[String, Texture2D] = {}
static var _masked: Dictionary[String, Texture2D] = {}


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
			_paint(canvas, entry.layer, entry.get("tint", Color.WHITE), entry.get("mask", ""))
		elif entry.has("legacy_body"):
			_draw_legacy_body(canvas, frame, entry.legacy_body)
		else:
			_legacy_head_layer(canvas, entry.legacy_head, entry.index, entry.get("under_hat", false))
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## The draw order for one look, back to front, without drawing: `{"layer": name, "tint": color,
## "mask": hat mask layer}` for NV art, `{"legacy_body": index}` for an old Set body, `{"legacy_head": slot, "index": i,
## "under_hat": bool}` for old hair, hat and glasses. `tests/avatar_stage.gd` checks it headless.
## A full-avatar Set is one whole character, the same for either frame: only its layer draws.
static func layers(gear: Dictionary, items: Dictionary) -> Array[Dictionary]:
	if items.get("outfit", {}).get("full_avatar", false):
		return [{"layer": items.outfit.avatar_layer}]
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
	var hair_id: String = head_gear.get("hair", "")
	var hat_id: String = head_gear.get("hat", "")
	var hair_art := _art(frame, hair_id)
	var hat_art := _art(frame, hat_id)
	# A redrawn hat cuts every hair layer under it with its mask (R2): base, NV1 and redrawn hair alike.
	var mask := hat_art + "_mask" if LAYERS.data.has(hat_art + "_mask") else ""
	if LAYERS.data.has(hat_art + "_back"):
		order.append({"layer": hat_art + "_back"})
	if "hair" not in occluded:
		if hair_id.is_empty() and frame == "female":
			order.append(_hair_layer("female_hair_back", mask))
		elif LAYERS.data.has(hair_art + "_back"):
			order.append(_hair_layer(hair_art + "_back", mask))
	var shirt_art := _art(frame, gear.get("shirt", ""))
	if items.has("shirt"):
		order.append({"layer": items.shirt.avatar_layer})
	elif ProfileArt.SETS.has(set_id):
		order.append({"legacy_body": ProfileArt.SETS[set_id]})
	elif LAYERS.data.has(shirt_art):
		order.append({"layer": shirt_art})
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
	var glasses_art := _art(frame, head_gear.get("glasses", ""))
	if head_items.has("glasses"):
		order.append({"layer": head_items.glasses.avatar_layer})
	elif LAYERS.data.has(glasses_art):
		order.append({"layer": glasses_art})
	else:
		order.append({"legacy_head": "glasses", "index": ProfileArt.GLASSES_IDS.get(head_gear.get("glasses", ""), -1)})
	var hat: int = ProfileArt.HAT_IDS.get(hat_id, 0)
	if head_items.has("hair"):
		order.append(_hair_layer(head_items.hair.avatar_layer, mask))
	elif hair_id.is_empty():
		order.append(_hair_layer(frame + "_hair", mask))
	elif LAYERS.data.has(hair_art):
		order.append(_hair_layer(hair_art, mask))
	else:
		order.append({"legacy_head": "hair", "index": ProfileArt.HAIR_IDS.get(hair_id, 0),
			"under_hat": HeadLayers.flag("hat", hat, "hair_under_hat")})
	if LAYERS.data.has(hat_art):
		order.append({"layer": hat_art})
	else:
		order.append({"legacy_head": "hat", "index": hat})
	return order


## The NV layer name of a redrawn item for this frame, or "" for any other item.
static func _art(frame: String, item_id: String) -> String:
	return "%s_%s" % [frame, NV_ART[item_id]] if NV_ART.has(item_id) else ""


static func _hair_layer(layer: String, mask: String) -> Dictionary:
	return {"layer": layer, "mask": mask} if not mask.is_empty() else {"layer": layer}


## The bag and shop thumbnail of a redrawn item, or null for any other item.
static func item_icon(item_id: String) -> Texture2D:
	if not NV_ART.has(item_id):
		return null
	var path := ART.path_join(NV_ART[item_id] + "_icon.png")
	return texture(NV_ART[item_id] + "_icon") if ResourceLoader.exists(path) else null


static func _paint(canvas: CanvasItem, layer: String, tint := Color.WHITE, mask := "") -> void:
	var origin: Array = LAYERS.data[layer]
	var sprite := texture(layer) if mask.is_empty() else masked(layer, mask)
	canvas.draw_texture_rect(sprite, Rect2(Vector2(origin[0], origin[1]), sprite.get_size()), false, tint)


## A hair layer cut by a hat mask, made once per pair on the CPU: the mask sits at its own origin, and
## hair outside the mask box is cut too.
static func masked(layer: String, mask: String) -> Texture2D:
	var key := layer + "|" + mask
	if not _masked.has(key):
		var hair := _image(layer)
		var cut := _image(mask)
		var aligned := Image.create_empty(hair.get_width(), hair.get_height(), false, Image.FORMAT_RGBA8)
		var offset := Vector2i(int(LAYERS.data[mask][0] - LAYERS.data[layer][0]),
			int(LAYERS.data[mask][1] - LAYERS.data[layer][1]))
		aligned.blit_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()), offset)
		var result := Image.create_empty(hair.get_width(), hair.get_height(), false, Image.FORMAT_RGBA8)
		result.blit_rect_mask(hair, aligned, Rect2i(Vector2i.ZERO, hair.get_size()), Vector2i.ZERO)
		result.generate_mipmaps()
		_masked[key] = ImageTexture.create_from_image(result)
	return _masked[key]


static func _image(layer: String) -> Image:
	var image := texture(layer).get_image()
	if image.is_compressed():
		image.decompress()
	image.clear_mipmaps()
	image.convert(Image.FORMAT_RGBA8)
	return image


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
