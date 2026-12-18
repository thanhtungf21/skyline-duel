extends SceneTree

## The shared front figure (SD-11 MB-22 A2): Túi, thẻ Nhân vật, Cửa hàng and ghế Phòng chờ all draw
## through `FigureStage.draw` → `Nv1.draw`. This checks that one path headless, in a few seconds:
## base parts for empty slots, NV1 pieces, hides_slots, legacy hair/shirt bridges, Sets, hidden
## slots, every NV1 layer's art, and that each screen still calls the shared stage.
## Run after changing avatar art, equipment looks or the front catalog:
## godot --headless --path . --script res://tests/avatar_stage.gd

const Catalog = preload("res://equipment/catalog.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const HeadLayers = preload("res://equipment/head_layers.gd")

## The four front screens and the node each draws its figure on.
const SCREENS := {
	"Túi": "res://ui/equipment.gd",
	"Nhân vật": "res://ui/player_menu.gd",
	"Cửa hàng": "res://ui/shop_panel.gd",
	"Phòng chờ": "res://ui/hub.gd",
}
const NV1_SLOTS := ["hat", "shirt", "glasses", "hair", "face", "eyes"]

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_base_parts()
	_check_nv1_pieces()
	_check_legacy_bridges()
	_check_pilot_shirt()
	_check_r2_batch()
	_check_sets()
	_check_hidden_slots()
	_check_layer_art()
	_check_screens_share_stage()
	if not failed:
		print("PASS: avatar stage — base parts, NV1 pieces, hides_slots, legacy bridges, Pilot shirt, R2 batch, Sets, hidden slots, layer art, four screens")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


## The look a screen would draw for this saved loadout, the same way the four screens build it.
func _order(loadout: Dictionary, hidden := PackedStringArray()) -> Array[Dictionary]:
	var rig = Rig.new(Catalog.fitting_look(loadout))
	rig.hidden = hidden
	var gear := Stage.gear(rig)
	return Nv1.layers(gear, Catalog.avatar_items(gear))


## Only what actually paints: NV1 layer names, `body:N` for an old body, `hair:N`/`hat:N`/`glasses:N`
## for old head art that has a picture.
func _drawn(order: Array[Dictionary]) -> PackedStringArray:
	var names := PackedStringArray()
	for entry: Dictionary in order:
		if entry.has("layer"):
			names.append(entry.layer)
		elif entry.has("legacy_body"):
			names.append("body:%d" % entry.legacy_body)
		elif not HeadLayers.entry(entry.legacy_head, entry.index).is_empty():
			names.append("%s:%d" % [entry.legacy_head, entry.index])
	return names


func _tint(order: Array[Dictionary], layer: String) -> Color:
	for entry: Dictionary in order:
		if entry.get("layer", "") == layer:
			return entry.get("tint", Color.WHITE)
	return Color.TRANSPARENT


func _check_base_parts() -> void:
	var male := _order({"frame": "male"})
	_check(_drawn(male) == PackedStringArray(["male_body", "male_head", "male_face", "male_whites", "male_iris",
		"male_brows", "male_hair"]), "An empty male look draws the NV0e base parts in order: %s" % [_drawn(male)])
	_check(_tint(male, "male_iris") == Nv1.DEFAULT_IRIS.male, "An empty Mắt slot keeps the default male iris")
	var female := _order({"frame": "female"})
	_check(_drawn(female) == PackedStringArray(["female_hair_back", "female_body", "female_head", "female_face",
		"female_whites", "female_iris", "female_brows", "female_hair"]),
		"An empty female look draws the back hair first, then the base parts: %s" % [_drawn(female)])
	_check(_tint(female, "female_iris") == Nv1.DEFAULT_IRIS.female, "An empty Mắt slot keeps the default female iris")


func _check_nv1_pieces() -> void:
	var rider := _drawn(_order({"frame": "male", "shirt": "shirt_nv1_rider"}))
	_check(rider[0] == "rider" and not "male_body" in rider, "An NV1 shirt replaces the base body")
	var fullface := _drawn(_order({"frame": "male", "hat": "hat_nv1_fullface", "hair": "hair_nv1_undercut",
		"glasses": "glasses_nv1_shades"}))
	_check(fullface == PackedStringArray(["male_body", "fullface"]),
		"A hat with hides_slots covers the head, hair and glasses: %s" % [fullface])
	var styled := _order({"frame": "female", "hair": "hair_nv1_undercut", "glasses": "glasses_nv1_shades",
		"face": "face_nv1_cheer", "eyes": "eyes_nv1_blue"})
	var names := _drawn(styled)
	_check(not "female_hair_back" in names and names.has("undercut") and not names.has("female_hair"),
		"Worn NV1 hair replaces both base hair layers")
	_check(names.has("cheer_face") and not names.has("female_face"), "An NV1 face replaces the base face")
	_check(names.find("shades") > names.find("female_brows") and names.find("shades") < names.find("undercut"),
		"NV1 glasses sit above the brows and under the hair")
	_check(_tint(styled, "female_iris") == Color(Catalog.item("eyes_nv1_blue").iris_color),
		"NV1 eyes tint the base iris")


func _check_legacy_bridges() -> void:
	var swept := _drawn(_order({"frame": "male", "hair": "hair_swept"}))
	_check(swept.has("hair:%d" % ProfileArt.HAIR_IDS.hair_swept) and not swept.has("male_hair"),
		"Legacy hair bridges onto the NV head instead of the base hair")
	var captain := _drawn(_order({"frame": "male", "hat": "hat_captain"}))
	_check(captain[-1] == "hat:%d" % ProfileArt.HAT_IDS.hat_captain, "A legacy hat bridges on top of the head")


## The R2 trial batch keeps its stat and battle art but draws NV layers in front (A4): hair back behind
## the shirt, glasses under the front hair, the hat's back first and its front last, its mask on every
## hair layer.
func _check_r2_batch() -> void:
	for frame in ["male", "female"]:
		var bob := _drawn(_order({"frame": frame, "hair": "hair_bob", "glasses": "glasses_round"}))
		_check(bob[0] == frame + "_hair_bob_back" and bob[1] == frame + "_body"
			and bob.find(frame + "_brows") < bob.find(frame + "_glasses_round")
			and bob.find(frame + "_glasses_round") < bob.find(frame + "_hair_bob") and bob[-1] == frame + "_hair_bob",
			"The %s Bob draws its back under the shirt and its front over the Round glasses: %s" % [frame, bob])
		var short := _drawn(_order({"frame": frame, "hair": "hair_short"}))
		_check(short.has(frame + "_hair_short") and not short.has(frame + "_hair"), "The %s Short hair is NV art" % frame)
		for hair in ["", "hair_short", "hair_bob", "hair_nv1_undercut"]:
			var order := _order({"frame": frame, "hair": hair, "hat": "hat_aviator"})
			var drawn := _drawn(order)
			var hair_layers: Array = Array(drawn.slice(1, drawn.size() - 1)).filter(func(name: String) -> bool:
				return name.contains("hair") or name == "undercut")
			_check(drawn[0] == frame + "_hat_aviator_back" and drawn[-1] == frame + "_hat_aviator"
				and not hair_layers.is_empty() and _masked(order) == hair_layers,
				"The %s Pilot hat cuts every hair layer under it (%s): %s" % [frame, hair, drawn])
	var base: Texture2D = Nv1.texture("female_hair")
	var cut: Texture2D = Nv1.masked("female_hair", "female_hat_aviator_mask")
	_check(cut.get_size() == base.get_size() and _opaque(cut) < _opaque(base) and _opaque(cut) > 0,
		"The hat mask keeps the hair under the crown and cuts the rest")
	for id in ["hair_short", "hair_bob", "hat_aviator", "glasses_round"]:
		_check(Catalog.icon(id) == Nv1.texture(id + "_icon") and Catalog.icon_tint(id) == Color.WHITE,
			"%s uses its NV icon" % id)
	var pilot := _drawn(_order({"frame": "male", "outfit": "outfit_male_pilot"}))
	_check(pilot.has("male_hair_short") and pilot[-1] == "male_hat_aviator",
		"The Pilot Set head wears the redrawn Short hair and Pilot hat: %s" % [pilot])


func _masked(order: Array[Dictionary]) -> Array:
	return order.filter(func(entry: Dictionary) -> bool: return entry.has("mask")).map(
		func(entry: Dictionary) -> String: return entry.layer)


func _opaque(texture: Texture2D) -> int:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.clear_mipmaps()
	var count := 0
	var alpha := image.get_data()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
		alpha = image.get_data()
	for index in range(3, alpha.size(), 4):
		if alpha[index] >= 128:
			count += 1
	return count


## The Pilot shirt stays stat gear for battle but draws its NV layers in front (A6).
func _check_pilot_shirt() -> void:
	for frame in ["male", "female"]:
		var pilot := Catalog.clothing_parts("shirt_pilot")
		pilot.frame = frame
		var drawn := _drawn(_order(pilot))
		_check(drawn.has(frame + "_pilot") and not drawn.has(frame + "_body") and not drawn.has("body:0"),
			"The %s Pilot shirt draws its NV layer: %s" % [frame, drawn])
	_check(Catalog.icon("shirt_pilot") == Nv1.texture("pilot_icon"), "The Pilot shirt uses its NV icon")
	_check(Catalog.profile_starter().get("shirt") == "shirt_pilot", "A new profile wears the Pilot shirt again")


func _check_sets() -> void:
	var ninja := _drawn(_order({"frame": "male", "outfit": "outfit_male_wind_ninja", "hair": "hair_nv1_undercut",
		"glasses": "glasses_nv1_shades"}))
	var ninja_hair := "hair:%d" % ProfileArt.HAIR_IDS[ProfileArt.SET_HEADS.outfit_male_wind_ninja.hair]
	_check(ninja[0] == "body:%d" % ProfileArt.SETS.outfit_male_wind_ninja and ninja.has(ninja_hair)
		and not ninja.has("undercut") and not ninja.has("shades"),
		"A Set draws its body and its own hair over the worn hair and glasses: %s" % [ninja])
	_check_full_avatar_set()


## A full-avatar Set (SD-11 Cầu Thủ) is one drawn character: the same single layer on either frame,
## the worn pieces kept under it with their stats, no loose parts, and off in the battle model.
func _check_full_avatar_set() -> void:
	var id := "set_soccer_striker"
	var under := {"hair": "hair_nv1_undercut", "shirt": "shirt_nv1_rider", "glasses": "glasses_nv1_shades"}
	_check(Catalog.can_equip(id) and Catalog.item(id).slot_type == "outfit", "Cầu Thủ is a wearable Set")
	for frame in ["male", "female"]:
		var loadout := under.duplicate()
		loadout.frame = frame
		loadout.outfit = id
		_check(_drawn(_order(loadout)) == PackedStringArray([id]),
			"Cầu Thủ draws only its own layer on the %s frame: %s" % [frame, _drawn(_order(loadout))])
		var shown := _drawn(_order(loadout, PackedStringArray(["outfit"])))
		_check(not shown.has(id) and shown.has("rider") and shown.has("undercut"),
			"Hiding Cầu Thủ on the %s frame shows the pieces under it: %s" % [frame, shown])
		var battle := Catalog.battle_look(loadout)
		_check(not battle.has("outfit") and Catalog.visible_art(loadout, "outfit").is_empty(),
			"The %s battle model takes Cầu Thủ off until MB-23 draws its battle art" % frame)
	_check(Catalog.item_stats(id) == Catalog.item_stats("outfit_male_wind_ninja") and not Catalog.item_stats(id).is_empty(),
		"Cầu Thủ adds the Set slot's stats")
	_check(Catalog.Wardrobe.parts(Catalog.item(id)).is_empty(), "Cầu Thủ grants no loose Áo, Quần, Giày or Mũ")
	_check(Catalog.icon(id) == Nv1.texture("set_soccer_striker_icon"), "Cầu Thủ uses its 192 px icon")


func _check_hidden_slots() -> void:
	var rig = Rig.new(Catalog.fitting_look({"frame": "male", "hair": "hair_nv1_undercut", "shirt": "shirt_nv1_rider"}))
	rig.hidden = PackedStringArray(["hair", "shirt"])
	var gear := Stage.gear(rig)
	_check(not gear.has("hair") and not gear.has("shirt") and gear.frame == "male" and rig.loadout.has("hair"),
		"Ẩn trang phục drops the slot from the figure but keeps it in the loadout")
	var names := _drawn(Nv1.layers(gear, Catalog.avatar_items(gear)))
	_check(names.has("male_hair") and names.has("male_body"), "A hidden slot shows its base part")


func _check_layer_art() -> void:
	var missing := PackedStringArray()
	var names := PackedStringArray(["female_hair_back"])
	for frame in ["male", "female"]:
		for part in ["body", "head", "face", "whites", "iris", "brows", "hair", "pilot", "hair_short", "hair_bob",
				"hair_bob_back", "hat_aviator", "hat_aviator_back", "hat_aviator_mask", "glasses_round"]:
			names.append("%s_%s" % [frame, part])
	for slot: String in NV1_SLOTS:
		for definition: Dictionary in Catalog.options(slot):
			if definition.get("avatar_only", false) and definition.has("avatar_layer"):
				names.append(definition.avatar_layer)
	for layer in names:
		if not Nv1.LAYERS.data.has(layer) or Nv1.texture(layer) == null:
			missing.append(layer)
	_check(names.size() > 15 and missing.is_empty(), "Every NV1 layer has its origin and picture: missing %s" % [missing])


func _check_screens_share_stage() -> void:
	for screen: String in SCREENS:
		var source := FileAccess.get_file_as_string(SCREENS[screen])
		_check("Stage.draw(" in source, "%s draws its figure through FigureStage" % screen)
