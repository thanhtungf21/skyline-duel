extends SceneTree

## SD-11 MB-11: Set gender in the catalog, the wear rule, and saving a look for each model.
## MB-6: the female head B (face F2, default hair T1) on the shared body.
## Run: godot --headless --path . --script res://tests/wardrobe_gender.gd
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const StyleB = preload("res://equipment/style_b_art.gd")
const HeadLayers = preload("res://equipment/head_layers.gd")

var failures := 0


func _initialize() -> void:
	_check_catalog()
	_check_rule()
	_check_playable()
	_check_saving()
	_check_female_head()
	if failures == 0:
		print("PASS wardrobe_gender: Set gender data, wear rule, playable looks, saving refuses the other model's Set, female head B")
	quit(failures)


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL " + message)


func _check_catalog() -> void:
	for definition: Dictionary in Catalog.options("outfit"):
		var id: String = definition.item_id
		var want := "female" if id.begins_with("outfit_female_") else "male"
		_check(Catalog.gender(id) == want, "%s declares gender %s" % [id, want])
		_check(Catalog.GENDER_NAMES.has(Catalog.gender(id)), "%s has a shown gender name" % id)
		# Option A of MB-6: the Set covers the head, its pieces fit the one shared body.
		for part: Dictionary in Wardrobe.parts(definition):
			_check(Catalog.gender(part.item_id).is_empty(), "%s fits both models" % part.item_id)
	for slot: String in ["shirt", "hat", "glasses", "hair", "weapon"]:
		for definition: Dictionary in Catalog.options(slot):
			if not definition.get("avatar_only", false):
				_check(Catalog.gender(definition.item_id).is_empty(), "%s fits both models" % definition.item_id)
	_check(Catalog.fits("shirt_nv1_rider", "male") and not Catalog.fits("shirt_nv1_rider", "female"),
		"The NV1 rider shirt fits the male SK1 body")
	_check(Catalog.fits("shirt_nv1_cheerleader", "female") and not Catalog.fits("shirt_nv1_cheerleader", "male"),
		"The NV1 cheerleader shirt fits the female SK1 body")


func _check_rule() -> void:
	_check(Catalog.fits("outfit_male_pilot", "male") and not Catalog.fits("outfit_male_pilot", "female"),
		"A male Set fits only the male model")
	_check(Catalog.fits("outfit_female_pilot", "female") and not Catalog.fits("outfit_female_pilot", "male"),
		"A female Set fits only the female model")
	_check(Catalog.fits("shirt_pilot", "male") and Catalog.fits("shirt_pilot", "female"), "A shirt fits both")
	_check(Catalog.frame({"frame": "female"}) == "female" and Catalog.frame({}) == "male",
		"Since MB-6 a female profile is drawn on the female model, a profile without one on the male")
	Catalog.PLAYABLE_FRAMES.assign(["male"])
	_check(Catalog.frame({"frame": "female"}) == "male", "A model with no playable head falls back to male")
	Catalog.PLAYABLE_FRAMES.assign(["male", "female"])


func _check_playable() -> void:
	var look := {"frame": "female", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	Catalog.PLAYABLE_FRAMES.assign(["male"])
	_check(Catalog.playable_loadout(look).get("outfit") == "outfit_male_pilot"
		and Catalog.playable_loadout(look).frame == "male", "Without a female head the profile keeps its male Set")
	Catalog.PLAYABLE_FRAMES.assign(["male", "female"])
	var female := Catalog.playable_loadout(look)
	_check(female.frame == "female" and not female.has("outfit") and female.get("hair") == "hair_short",
		"A female model drops the male Set and keeps the shared hair")
	var shirt := Catalog.playable_loadout(Catalog.clothing_parts("shirt_pilot").merged({"frame": "female"}))
	_check(shirt.get("shirt") == "shirt_pilot" and shirt.has("pants") and shirt.has("boots"),
		"A female model wears the Pilot shirt with its pants and boots")
	_check(Catalog.fitting_look(look).frame == "female", "The front look keeps the female model")


func _check_saving() -> void:
	var profile := {"items": [], "loadouts": [], "active_loadout_id": "default"}
	for id in ["outfit_male_pilot", "hair_short"]:
		profile.items.append(Profile.new_item(id))
	var male := {"frame": "male", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	_check(Profile._set_loadout(profile, male) == OK, "A male profile saves the male Set")
	var female := {"frame": "female", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	_check(Profile._set_loadout(profile, female) == ERR_INVALID_DATA, "A female profile cannot save a male Set")
	_check(Profile._set_loadout(profile, {"frame": "female", "hair": "hair_short"}) == OK,
		"A female profile saves the shared hair")


func _check_female_head() -> void:
	var kit := Catalog.clothing_parts("shirt_pilot")
	var male := ProfileArt.look(kit.merged({"hair": "hair_bob"}))
	var female := ProfileArt.look(kit.merged({"frame": "female", "hair": "hair_bob"}))
	_check(not male.has("female") and female.get("female") == true and female.hair == male.hair
		and female.body == male.body and StyleB.applies(female),
		"A female loadout draws in style B on the same body and hair, flagged female")
	var bare := ProfileArt.look(kit.merged({"frame": "female"}))
	_check(bare.hair == ProfileArt.HAIR_IDS[ProfileArt.FEMALE_DEFAULT_HAIR]
		and ProfileArt.look(kit).hair == ProfileArt.HAIR_IDS["hair_short"],
		"With the hair slot empty the female head wears T1 and the male head hair_short")
	_check(not Catalog.can_equip(ProfileArt.FEMALE_DEFAULT_HAIR), "T1 is a head layer, not an item for sale")
	_check(ProfileArt.look({"frame": "female", "outfit": "outfit_female_pilot"}).is_empty(),
		"A female Set without B art still has no B look")
	for face in ["", "blink", "cry", "sad"]:
		var his := StyleB.side_face_texture(face, true, false)
		var hers := StyleB.side_face_texture(face, true, true)
		_check(hers != his and hers.get_size() == his.get_size(), "Female side face '%s' replaces the male one" % face)
		var a := his.get_image()
		var b := hers.get_image()
		a.decompress()
		b.decompress()
		var differ := 0
		for y in range(0, a.get_height(), 3):
			for x in range(0, a.get_width(), 3):
				if absf(a.get_pixel(x, y).a - b.get_pixel(x, y).a) > 0.02:
					differ += 1
		_check(differ == 0, "Female side face '%s' keeps the male outline (%d pixels differ)" % [face, differ])
	_check(StyleB.FEMALE_HEAD_FRONT.get_size() == StyleB.HEAD_FRONT.get_size(), "The female front head has the male size")
	var layers := StyleB.front_layers(female)
	_check(layers.any(func(layer: Dictionary) -> bool: return layer.texture == StyleB.FEMALE_HEAD_FRONT)
		and not layers.any(func(layer: Dictionary) -> bool: return layer.texture == StyleB.HEAD_FRONT),
		"The female front figure uses the female head only")
	var t1 := HeadLayers.entry("hair", ProfileArt.HAIR_IDS[ProfileArt.FEMALE_DEFAULT_HAIR])
	_check(HeadLayers.rect("hair", int(t1.index), "front") == Rect2(335, 301, 1044, 930)
		and HeadLayers.texture("hair", int(t1.index), "front").get_size() == Vector2(522, 465),
		"T1 front crop is widened on its own entry and matches its texture")
